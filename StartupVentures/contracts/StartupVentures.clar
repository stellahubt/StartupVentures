;; StartupVentures Smart Contract - Tech Startup Funding Platform

;; Define venture status values
(define-constant PHASE-LAUNCH u1)
(define-constant PHASE-SCALING u2)
(define-constant PHASE-DISSOLVED u3)
(define-constant PHASE-DORMANT u4)

;; Error constants
(define-constant ERR_VENTURE_NOT_FOUND (err u600))
(define-constant ERR_VENTURE_CAPITALIZED (err u601))
(define-constant ERR_VENTURE_COLLAPSED (err u602))
(define-constant ERR_NOT_FOUNDER (err u603))
(define-constant ERR_OBJECTIVES_INCOMPLETE (err u604))
(define-constant ERR_INVALID_CAPITAL (err u605))
(define-constant ERR_INVALID_OBJECTIVES (err u606))
(define-constant ERR_INVALID_BACKING (err u607))
(define-constant ERR_INVALID_VENTURE_ID (err u608))
(define-constant ERR_INVALID_PHASE (err u609))
(define-constant ERR_VENTURE_DORMANT (err u610))
(define-constant ERR_INVALID_RUNWAY (err u611))

(define-map startup-ventures 
    uint 
    {
        founder: principal, 
        capital-required: uint, 
        backing-secured: uint, 
        key-objectives: uint, 
        objectives-achieved: uint,
        phase: uint,
        dissolved: bool,
        runway-end: uint
    })

(define-map angel-investments 
    {
        venture-id: uint, 
        angel: principal
    } 
    uint)

(define-data-var venture-counter uint u0)

;; Validation helper functions
(define-private (is-valid-capital (capital uint))
    (> capital u0))

(define-private (is-valid-objectives (objectives uint))
    (and (> objectives u0) (<= objectives u10)))

(define-private (is-valid-runway (runway uint))
    (and 
        (> runway u0)
        (<= runway u52560)
    ))

(define-private (is-valid-venture-id (venture-id uint))
    (< venture-id (var-get venture-counter)))

(define-private (is-launching (venture uint))
    (let ((venture-data (unwrap! (map-get? startup-ventures venture) false)))
        (is-eq (get phase venture-data) PHASE-LAUNCH)))

(define-private (is-dormant (venture uint))
    (let ((venture-data (unwrap! (map-get? startup-ventures venture) false)))
        (and (is-eq (get phase venture-data) PHASE-LAUNCH)
             (>= block-height (get runway-end venture-data)))))

(define-public (establish-venture (capital-required uint) (key-objectives uint) (runway uint))
    (begin
        (asserts! (is-valid-capital capital-required) ERR_INVALID_CAPITAL)
        (asserts! (is-valid-objectives key-objectives) ERR_INVALID_OBJECTIVES)
        (asserts! (is-valid-runway runway) ERR_INVALID_RUNWAY)
        (let ((id (var-get venture-counter)))
            (map-set startup-ventures id {
                founder: tx-sender, 
                capital-required: capital-required, 
                backing-secured: u0, 
                key-objectives: key-objectives, 
                objectives-achieved: u0,
                phase: PHASE-LAUNCH,
                dissolved: false,
                runway-end: (+ block-height runway)
            })
            (var-set venture-counter (+ id u1))
            (ok id)
        )
    )
)

(define-public (provide-backing (venture-id uint) (backing uint))
    (begin
        (asserts! (is-valid-venture-id venture-id) ERR_INVALID_VENTURE_ID)
        (asserts! (> backing u0) ERR_INVALID_BACKING)
        (asserts! (is-launching venture-id) ERR_INVALID_PHASE)
        (asserts! (not (is-dormant venture-id)) ERR_VENTURE_DORMANT)
        (let ((venture (unwrap! (map-get? startup-ventures venture-id) ERR_VENTURE_NOT_FOUND)))
            (let ((backing-secured (get backing-secured venture)))
                (if (< backing-secured (get capital-required venture))
                    (let ((new-backing (+ backing-secured backing)))
                        (begin
                            (try! (stx-transfer? backing tx-sender (get founder venture)))
                            (map-set startup-ventures venture-id (merge venture {backing-secured: new-backing}))
                            (map-set angel-investments {venture-id: venture-id, angel: tx-sender} backing)
                            (ok true)
                        ))
                    (ok false)
                )
            )
        )
    )
)

(define-public (achieve-objective (venture-id uint))
    (begin
        (asserts! (is-valid-venture-id venture-id) ERR_INVALID_VENTURE_ID)
        (asserts! (is-launching venture-id) ERR_INVALID_PHASE)
        (asserts! (not (is-dormant venture-id)) ERR_VENTURE_DORMANT)
        (let ((venture (unwrap! (map-get? startup-ventures venture-id) ERR_VENTURE_NOT_FOUND)))
            (asserts! (is-eq tx-sender (get founder venture)) ERR_NOT_FOUNDER)
            (let ((objectives-achieved (get objectives-achieved venture))
                  (key-objectives (get key-objectives venture)))
                (if (< objectives-achieved key-objectives)
                    (let ((new-objectives (+ objectives-achieved u1)))
                        (map-set startup-ventures venture-id 
                            (merge venture {
                                objectives-achieved: new-objectives,
                                phase: (if (is-eq new-objectives key-objectives) 
                                            PHASE-SCALING 
                                            PHASE-LAUNCH)
                            }))
                        (ok true))
                    ERR_OBJECTIVES_INCOMPLETE
                )
            )
        )
    )
)

(define-public (disburse-capital (venture-id uint))
    (begin
        (asserts! (is-valid-venture-id venture-id) ERR_INVALID_VENTURE_ID)
        (asserts! (not (is-dormant venture-id)) ERR_VENTURE_DORMANT)
        (let ((venture (unwrap! (map-get? startup-ventures venture-id) ERR_VENTURE_NOT_FOUND)))
            (asserts! (is-eq tx-sender (get founder venture)) ERR_NOT_FOUNDER)
            (asserts! (is-eq (get phase venture) PHASE-SCALING) ERR_OBJECTIVES_INCOMPLETE)
            (let ((objectives-achieved (get objectives-achieved venture))
                  (capital-required (get capital-required venture))
                  (backing-secured (get backing-secured venture)))
                (if (>= backing-secured capital-required)
                    (begin
                        (try! (stx-transfer? 
                            (* (/ objectives-achieved (get key-objectives venture)) backing-secured) 
                            (get founder venture) 
                            tx-sender))
                        (ok true))
                    (ok false)
                )
            )
        )
    )
)

(define-private (handle-angel-exit (venture-id uint))
    (let ((venture (unwrap! (map-get? startup-ventures venture-id) ERR_VENTURE_NOT_FOUND)))
        (if (or (< (get objectives-achieved venture) (get key-objectives venture))
                (is-dormant venture-id))
            (let ((investment (unwrap! (map-get? angel-investments {venture-id: venture-id, angel: tx-sender}) ERR_VENTURE_COLLAPSED)))
                (begin
                    (try! (stx-transfer? investment (get founder venture) tx-sender))
                    (map-set startup-ventures venture-id 
                        (merge venture {
                            phase: PHASE-DISSOLVED,
                            dissolved: true
                        }))
                    (ok true))
            )
            (ok false)
        )
    )
)

(define-public (exit-investment (venture-id uint))
    (begin
        (asserts! (is-valid-venture-id venture-id) ERR_INVALID_VENTURE_ID)
        (let ((venture (unwrap! (map-get? startup-ventures venture-id) ERR_VENTURE_NOT_FOUND)))
            (if (is-eq (get phase venture) PHASE-LAUNCH)
                (handle-angel-exit venture-id)
                ERR_INVALID_PHASE
            )
        )
    )
)
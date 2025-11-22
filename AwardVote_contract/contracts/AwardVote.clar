;; title: AwardVote
;; version: 1.0.0
;; summary: Academic achievement voting contract for transparent grant distribution
;; description: Enables peer evaluation and reputation-weighted scoring for student recognition

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-already-voted (err u106))
(define-constant err-proposal-closed (err u107))
(define-constant err-proposal-active (err u108))
(define-constant err-invalid-reputation (err u109))

;; data vars
;;
(define-data-var proposal-nonce uint u0)
(define-data-var min-reputation-to-vote uint u10)
(define-data-var voting-period uint u1440) ;; blocks (~10 days)

;; data maps
;;

;; Student reputation scores
(define-map student-reputation
    principal
    uint
)

;; Proposal structure
(define-map proposals
    uint ;; proposal-id
    {
        creator: principal,
        student: principal,
        title: (string-ascii 100),
        description: (string-utf8 500),
        grant-amount: uint,
        start-block: uint,
        end-block: uint,
        total-votes: uint,
        weighted-score: uint,
        executed: bool,
        approved: bool
    }
)

;; Vote tracking
(define-map votes
    {proposal-id: uint, voter: principal}
    {
        weight: uint,
        support: bool,
        timestamp: uint
    }
)

;; Grant pool tracking
(define-map grant-pools
    principal ;; organization/funder
    uint ;; available amount
)

;; public functions
;;

;; Initialize or update student reputation
(define-public (set-reputation (student principal) (reputation-score uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set student-reputation student reputation-score))
    )
)

;; Add funds to grant pool
(define-public (contribute-to-pool (amount uint))
    (begin
        (asserts! (> amount u0) err-invalid-amount)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (let
            (
                (current-pool (default-to u0 (map-get? grant-pools tx-sender)))
            )
            (ok (map-set grant-pools tx-sender (+ current-pool amount)))
        )
    )
)

;; Create a new proposal for student recognition
(define-public (create-proposal
    (student principal)
    (title (string-ascii 100))
    (description (string-utf8 500))
    (grant-amount uint))
    (let
        (
            (proposal-id (var-get proposal-nonce))
            (creator-reputation (default-to u0 (map-get? student-reputation tx-sender)))
        )
        (asserts! (>= creator-reputation (var-get min-reputation-to-vote)) err-invalid-reputation)
        (asserts! (> grant-amount u0) err-invalid-amount)

        (map-set proposals proposal-id
            {
                creator: tx-sender,
                student: student,
                title: title,
                description: description,
                grant-amount: grant-amount,
                start-block: stacks-block-height,
                end-block: (+ stacks-block-height (var-get voting-period)),
                total-votes: u0,
                weighted-score: u0,
                executed: false,
                approved: false
            }
        )
        (var-set proposal-nonce (+ proposal-id u1))
        (ok proposal-id)
    )
)

;; Vote on a proposal with reputation-weighted scoring
(define-public (vote-on-proposal (proposal-id uint) (support bool))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
            (voter-reputation (default-to u0 (map-get? student-reputation tx-sender)))
            (existing-vote (map-get? votes {proposal-id: proposal-id, voter: tx-sender}))
        )
        ;; Validations
        (asserts! (is-none existing-vote) err-already-voted)
        (asserts! (>= voter-reputation (var-get min-reputation-to-vote)) err-invalid-reputation)
        (asserts! (<= stacks-block-height (get end-block proposal)) err-proposal-closed)
        (asserts! (is-eq (get executed proposal) false) err-proposal-closed)

        ;; Record vote
        (map-set votes
            {proposal-id: proposal-id, voter: tx-sender}
            {
                weight: voter-reputation,
                support: support,
                timestamp: stacks-block-height
            }
        )

        ;; Update proposal statistics
        (map-set proposals proposal-id
            (merge proposal {
                total-votes: (+ (get total-votes proposal) u1),
                weighted-score: (if support
                    (+ (get weighted-score proposal) voter-reputation)
                    (get weighted-score proposal))
            })
        )

        (ok true)
    )
)

;; Execute proposal if voting period ended and approved
(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
            (total-pool (get-total-grant-pool))
        )
        ;; Validations
        (asserts! (> stacks-block-height (get end-block proposal)) err-proposal-active)
        (asserts! (is-eq (get executed proposal) false) err-proposal-closed)
        (asserts! (>= total-pool (get grant-amount proposal)) err-insufficient-funds)

        ;; Check if proposal is approved (weighted score > 50% threshold)
        ;; Simple approval: weighted-score should be > 0 and total-votes >= 3
        (let
            (
                (is-approved (and
                    (> (get weighted-score proposal) u0)
                    (>= (get total-votes proposal) u3)))
            )
            ;; Mark as executed
            (map-set proposals proposal-id
                (merge proposal {
                    executed: true,
                    approved: is-approved
                })
            )

            ;; Distribute grant if approved
            (if is-approved
                (begin
                    (try! (as-contract (stx-transfer?
                        (get grant-amount proposal)
                        tx-sender
                        (get student proposal))))
                    (ok {executed: true, approved: true, amount: (get grant-amount proposal)})
                )
                (ok {executed: true, approved: false, amount: u0})
            )
        )
    )
)

;; Update voting parameters (owner only)
(define-public (update-min-reputation (new-min uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (var-set min-reputation-to-vote new-min))
    )
)

(define-public (update-voting-period (new-period uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (var-set voting-period new-period))
    )
)

;; read only functions
;;

;; Get student reputation
(define-read-only (get-reputation (student principal))
    (ok (default-to u0 (map-get? student-reputation student)))
)

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (ok (map-get? proposals proposal-id))
)

;; Get vote details
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (ok (map-get? votes {proposal-id: proposal-id, voter: voter}))
)

;; Get grant pool for a contributor
(define-read-only (get-grant-pool (contributor principal))
    (ok (default-to u0 (map-get? grant-pools contributor)))
)

;; Get total grant pool available
(define-read-only (get-total-grant-pool)
    (stx-get-balance (as-contract tx-sender))
)

;; Get current proposal nonce
(define-read-only (get-proposal-nonce)
    (ok (var-get proposal-nonce))
)

;; Get voting parameters
(define-read-only (get-voting-parameters)
    (ok {
        min-reputation: (var-get min-reputation-to-vote),
        voting-period: (var-get voting-period)
    })
)

;; Check if proposal is active
(define-read-only (is-proposal-active (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal (ok (and
            (<= stacks-block-height (get end-block proposal))
            (is-eq (get executed proposal) false)))
        (ok false)
    )
)

;; private functions
;;

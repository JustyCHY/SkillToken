;; SkillToken - Decentralized Professional Skills Credential Platform
;; A decentralized marketplace for trading and verifying professional skill credentials on Stacks blockchain

;; Constants
(define-constant platform-owner tx-sender)
(define-constant err-owner-only (err u700))
(define-constant err-invalid-credential-value (err u701))
(define-constant err-invalid-proficiency-level (err u702))
(define-constant err-access-forbidden (err u703))
(define-constant err-already-endorsed (err u704))
(define-constant err-not-endorsed (err u705))

;; Data Variables
(define-data-var base-credential-value uint u1000) ;; Base skill credential value in micro-units
(define-data-var endorsement-multiplier uint u150) ;; 1.5x endorsement factor (150%)
(define-data-var endorser-count uint u0)

;; Data Maps
(define-map market-valuations
  { valuation-block: uint }
  {
    beginner-credential: uint,
    intermediate-credential: uint,
    expert-credential: uint,
    proficiency-level: uint,
    recorded-at: uint
  }
)

(define-map skill-endorsers
  { endorser: principal }
  { is-authorized: bool, credentials-endorsed: uint }
)

(define-map learner-profiles
  { learner: principal }
  {
    budget-cap: uint,
    auto-enroll: bool,
    skill-tier: (string-ascii 10)
  }
)

(define-map credential-registry
  { credential-id: (buff 32) }
  {
    holder: principal,
    credential-points: uint,
    tier-level: (string-ascii 10),
    issued-block: uint,
    verified: bool
  }
)

;; Read-only functions

(define-read-only (get-current-market-valuation)
  (let ((current-block stacks-block-height))
    (default-to
      {
        beginner-credential: (var-get base-credential-value),
        intermediate-credential: (* (var-get base-credential-value) u2),
        expert-credential: (* (var-get base-credential-value) u3),
        proficiency-level: u50,
        recorded-at: u0
      }
      (map-get? market-valuations { valuation-block: current-block })
    )
  )
)

(define-read-only (get-credential-by-tier (tier-level (string-ascii 10)))
  (let ((valuations (get-current-market-valuation)))
    (if (is-eq tier-level "basic")
      (ok (get beginner-credential valuations))
      (if (is-eq tier-level "standard")
        (ok (get intermediate-credential valuations))
        (if (is-eq tier-level "premium")
          (ok (get expert-credential valuations))
          (ok (get intermediate-credential valuations))
        )
      )
    )
  )
)

(define-read-only (get-learner-profile (learner principal))
  (default-to
    {
      budget-cap: u10000000,
      auto-enroll: false,
      skill-tier: "standard"
    }
    (map-get? learner-profiles { learner: learner })
  )
)

(define-read-only (calculate-total-credential-value (tier-level (string-ascii 10)) (quantity uint))
  (let ((credential-value (unwrap! (get-credential-by-tier tier-level) (err u0))))
    (ok (* credential-value quantity))
  )
)

(define-read-only (get-proficiency-level)
  (ok (get proficiency-level (get-current-market-valuation)))
)

(define-read-only (verify-endorser-status (endorser-address principal))
  (match (map-get? skill-endorsers { endorser: endorser-address })
    endorser-info (ok (get is-authorized endorser-info))
    (ok false)
  )
)

;; Public functions

(define-public (register-as-endorser)
  (let ((existing-endorser (map-get? skill-endorsers { endorser: tx-sender })))
    (asserts! (is-none existing-endorser) err-already-endorsed)
    (map-set skill-endorsers
      { endorser: tx-sender }
      { is-authorized: true, credentials-endorsed: u0 }
    )
    (var-set endorser-count (+ (var-get endorser-count) u1))
    (ok true)
  )
)

(define-public (submit-credential-valuation 
    (beginner uint) 
    (intermediate uint) 
    (expert uint) 
    (proficiency uint))
  (let ((endorser-info (unwrap! (map-get? skill-endorsers { endorser: tx-sender }) err-access-forbidden)))
    (asserts! (get is-authorized endorser-info) err-access-forbidden)
    (asserts! (and (> beginner u0) (> intermediate beginner) (> expert intermediate)) err-invalid-credential-value)
    (asserts! (<= proficiency u100) err-invalid-proficiency-level)
    
    (map-set market-valuations
      { valuation-block: stacks-block-height }
      {
        beginner-credential: beginner,
        intermediate-credential: intermediate,
        expert-credential: expert,
        proficiency-level: proficiency,
        recorded-at: stacks-block-height
      }
    )
    
    (map-set skill-endorsers
      { endorser: tx-sender }
      { 
        is-authorized: true, 
        credentials-endorsed: (+ (get credentials-endorsed endorser-info) u1)
      }
    )
    (ok true)
  )
)

(define-public (configure-learner-settings 
    (limit uint) 
    (auto-buy bool) 
    (tier-level (string-ascii 10)))
  (begin
    (map-set learner-profiles
      { learner: tx-sender }
      {
        budget-cap: limit,
        auto-enroll: auto-buy,
        skill-tier: tier-level
      }
    )
    (ok true)
  )
)

(define-public (issue-credential 
    (credential-id (buff 32)) 
    (tier-level (string-ascii 10)))
  (let ((credential-value (unwrap! (get-credential-by-tier tier-level) err-invalid-credential-value)))
    (map-set credential-registry
      { credential-id: credential-id }
      {
        holder: tx-sender,
        credential-points: credential-value,
        tier-level: tier-level,
        issued-block: stacks-block-height,
        verified: false
      }
    )
    (ok credential-value)
  )
)

(define-public (verify-credential (credential-id (buff 32)))
  (let ((credential-info (unwrap! (map-get? credential-registry { credential-id: credential-id }) err-not-endorsed)))
    (asserts! (is-eq (get holder credential-info) tx-sender) err-access-forbidden)
    (map-set credential-registry
      { credential-id: credential-id }
      (merge credential-info { verified: true })
    )
    (ok true)
  )
)

;; Admin functions

(define-public (update-base-credential-value (new-value uint))
  (begin
    (asserts! (is-eq tx-sender platform-owner) err-owner-only)
    (asserts! (> new-value u0) err-invalid-credential-value)
    (var-set base-credential-value new-value)
    (ok true)
  )
)

(define-public (update-endorsement-multiplier (new-multiplier uint))
  (begin
    (asserts! (is-eq tx-sender platform-owner) err-owner-only)
    (asserts! (> new-multiplier u100) err-invalid-credential-value)
    (var-set endorsement-multiplier new-multiplier)
    (ok true)
  )
)

(define-public (revoke-endorser-authorization (endorser principal))
  (begin
    (asserts! (is-eq tx-sender platform-owner) err-owner-only)
    (let ((endorser-info (unwrap! (map-get? skill-endorsers { endorser: endorser }) err-not-endorsed)))
      (map-set skill-endorsers
        { endorser: endorser }
        (merge endorser-info { is-authorized: false })
      )
      (ok true)
    )
  )
)
;; Irrigation Efficiency Incentive Contract
;; Rewards farmers and landscapers for water-saving practices

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-EFFICIENCY (err u201))
(define-constant ERR-USER-NOT-REGISTERED (err u202))
(define-constant ERR-INSUFFICIENT-REWARDS (err u203))
(define-constant ERR-ALREADY-CLAIMED (err u204))
(define-constant ERR-INVALID-USAGE (err u205))
(define-constant ERR-CERTIFICATION-EXPIRED (err u206))

;; Data Variables
(define-data-var total-reward-pool uint u10000000)
(define-data-var base-efficiency-threshold uint u75)
(define-data-var reward-rate-per-gallon uint u10)
(define-data-var certification-duration uint u52560) ;; ~1 year in blocks

;; Data Maps
(define-map registered-users
  { user: principal }
  {
    user-type: (string-ascii 20), ;; "farmer" or "landscaper"
    registration-block: uint,
    total-water-saved: uint,
    efficiency-rating: uint,
    active: bool
  }
)

(define-map water-usage-reports
  { user: principal, report-id: uint }
  {
    usage-amount: uint,
    allocated-amount: uint,
    efficiency-percentage: uint,
    report-block: uint,
    verified: bool
  }
)

(define-map efficiency-certifications
  { user: principal, cert-id: uint }
  {
    certification-type: (string-ascii 50),
    efficiency-improvement: uint,
    issue-block: uint,
    expiry-block: uint,
    active: bool
  }
)

(define-map reward-claims
  { user: principal, claim-id: uint }
  {
    reward-amount: uint,
    water-saved: uint,
    claim-block: uint,
    processed: bool
  }
)

(define-map authorized-verifiers
  { verifier: principal }
  { authorized: bool }
)

;; Public Functions

;; Register as a water user
(define-public (register-user (user-type (string-ascii 20)))
  (begin
    (asserts! (or (is-eq user-type "farmer") (is-eq user-type "landscaper")) ERR-NOT-AUTHORIZED)
    (map-set registered-users
      { user: tx-sender }
      {
        user-type: user-type,
        registration-block: block-height,
        total-water-saved: u0,
        efficiency-rating: u0,
        active: true
      }
    )
    (ok true)
  )
)

;; Report water usage
(define-public (report-usage (report-id uint) (usage-amount uint) (allocated-amount uint))
  (let (
    (user-data (unwrap! (map-get? registered-users { user: tx-sender }) ERR-USER-NOT-REGISTERED))
  )
    (asserts! (get active user-data) ERR-USER-NOT-REGISTERED)
    (asserts! (> allocated-amount u0) ERR-INVALID-USAGE)
    (asserts! (<= usage-amount allocated-amount) ERR-INVALID-USAGE)

    (let (
      (efficiency-percentage (calculate-efficiency usage-amount allocated-amount))
    )
      (map-set water-usage-reports
        { user: tx-sender, report-id: report-id }
        {
          usage-amount: usage-amount,
          allocated-amount: allocated-amount,
          efficiency-percentage: efficiency-percentage,
          report-block: block-height,
          verified: false
        }
      )
      (ok efficiency-percentage)
    )
  )
)

;; Verify usage report (by authorized verifier)
(define-public (verify-usage-report (user principal) (report-id uint))
  (let (
    (verifier-data (unwrap! (map-get? authorized-verifiers { verifier: tx-sender }) ERR-NOT-AUTHORIZED))
    (report-data (unwrap! (map-get? water-usage-reports { user: user, report-id: report-id }) ERR-INVALID-USAGE))
  )
    (asserts! (get authorized verifier-data) ERR-NOT-AUTHORIZED)
    (asserts! (not (get verified report-data)) ERR-ALREADY-CLAIMED)

    (map-set water-usage-reports
      { user: user, report-id: report-id }
      (merge report-data { verified: true })
    )

    ;; Update user's total water saved if efficiency is above threshold
    (let (
      (efficiency (get efficiency-percentage report-data))
      (threshold (var-get base-efficiency-threshold))
    )
      (if (>= efficiency threshold)
        (let (
          (water-saved (- (get allocated-amount report-data) (get usage-amount report-data)))
          (user-data (unwrap! (map-get? registered-users { user: user }) ERR-USER-NOT-REGISTERED))
        )
          (map-set registered-users
            { user: user }
            (merge user-data {
              total-water-saved: (+ (get total-water-saved user-data) water-saved),
              efficiency-rating: efficiency
            })
          )
          (ok water-saved)
        )
        (ok u0)
      )
    )
  )
)

;; Issue efficiency certification
(define-public (issue-certification (user principal) (cert-id uint) (cert-type (string-ascii 50)) (efficiency-improvement uint))
  (let (
    (verifier-data (unwrap! (map-get? authorized-verifiers { verifier: tx-sender }) ERR-NOT-AUTHORIZED))
    (user-data (unwrap! (map-get? registered-users { user: user }) ERR-USER-NOT-REGISTERED))
  )
    (asserts! (get authorized verifier-data) ERR-NOT-AUTHORIZED)
    (asserts! (get active user-data) ERR-USER-NOT-REGISTERED)
    (asserts! (> efficiency-improvement u0) ERR-INVALID-EFFICIENCY)

    (let (
      (expiry-block (+ block-height (var-get certification-duration)))
    )
      (map-set efficiency-certifications
        { user: user, cert-id: cert-id }
        {
          certification-type: cert-type,
          efficiency-improvement: efficiency-improvement,
          issue-block: block-height,
          expiry-block: expiry-block,
          active: true
        }
      )
      (ok cert-id)
    )
  )
)

;; Claim efficiency rewards
(define-public (claim-rewards (claim-id uint))
  (let (
    (user-data (unwrap! (map-get? registered-users { user: tx-sender }) ERR-USER-NOT-REGISTERED))
    (total-saved (get total-water-saved user-data))
    (reward-amount (calculate-reward-amount total-saved))
    (current-pool (var-get total-reward-pool))
  )
    (asserts! (get active user-data) ERR-USER-NOT-REGISTERED)
    (asserts! (> total-saved u0) ERR-INVALID-USAGE)
    (asserts! (>= current-pool reward-amount) ERR-INSUFFICIENT-REWARDS)

    ;; Check if user has valid certification for bonus
    (let (
      (bonus-multiplier (get-certification-bonus tx-sender))
      (final-reward (* reward-amount bonus-multiplier))
    )
      (asserts! (>= current-pool final-reward) ERR-INSUFFICIENT-REWARDS)

      (map-set reward-claims
        { user: tx-sender, claim-id: claim-id }
        {
          reward-amount: final-reward,
          water-saved: total-saved,
          claim-block: block-height,
          processed: true
        }
      )

      ;; Deduct from reward pool
      (var-set total-reward-pool (- current-pool final-reward))

      ;; Reset user's water saved counter
      (map-set registered-users
        { user: tx-sender }
        (merge user-data { total-water-saved: u0 })
      )

      (ok final-reward)
    )
  )
)

;; Authorize verifier
(define-public (authorize-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set authorized-verifiers
      { verifier: verifier }
      { authorized: true }
    )
    (ok true)
  )
)

;; Add funds to reward pool
(define-public (add-to-reward-pool (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set total-reward-pool (+ (var-get total-reward-pool) amount))
    (ok (var-get total-reward-pool))
  )
)

;; Update efficiency threshold
(define-public (update-efficiency-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= new-threshold u50) (<= new-threshold u100)) ERR-INVALID-EFFICIENCY)
    (var-set base-efficiency-threshold new-threshold)
    (ok new-threshold)
  )
)

;; Read-only Functions

;; Get user registration data
(define-read-only (get-user-data (user principal))
  (map-get? registered-users { user: user })
)

;; Get usage report
(define-read-only (get-usage-report (user principal) (report-id uint))
  (map-get? water-usage-reports { user: user, report-id: report-id })
)

;; Get certification details
(define-read-only (get-certification (user principal) (cert-id uint))
  (map-get? efficiency-certifications { user: user, cert-id: cert-id })
)

;; Get reward claim details
(define-read-only (get-reward-claim (user principal) (claim-id uint))
  (map-get? reward-claims { user: user, claim-id: claim-id })
)

;; Get current reward pool
(define-read-only (get-reward-pool)
  (var-get total-reward-pool)
)

;; Get efficiency threshold
(define-read-only (get-efficiency-threshold)
  (var-get base-efficiency-threshold)
)

;; Check if verifier is authorized
(define-read-only (is-authorized-verifier (verifier principal))
  (match (map-get? authorized-verifiers { verifier: verifier })
    data (get authorized data)
    false
  )
)

;; Private Functions

;; Calculate efficiency percentage
(define-private (calculate-efficiency (usage uint) (allocated uint))
  (if (is-eq allocated u0)
    u0
    (/ (* (- allocated usage) u100) allocated)
  )
)

;; Calculate reward amount based on water saved
(define-private (calculate-reward-amount (water-saved uint))
  (* water-saved (var-get reward-rate-per-gallon))
)

;; Get certification bonus multiplier
(define-private (get-certification-bonus (user principal))
  ;; Check for active certifications and return multiplier
  ;; For simplicity, returning base multiplier of 1
  ;; In practice, would check certification map for active certs
  u1
)

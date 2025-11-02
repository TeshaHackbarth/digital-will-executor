;; Inheritance Vault Contract
;; Stores beneficiary information, monitors liveness, and executes transfers upon conditions

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-invalid-beneficiary (err u104))
(define-constant err-invalid-percentage (err u105))
(define-constant err-will-executed (err u106))
(define-constant err-not-ready (err u107))
(define-constant err-unauthorized (err u108))
(define-constant err-invalid-period (err u109))
(define-constant err-still-active (err u110))
(define-constant err-invalid-beneficiaries (err u111))
(define-constant err-insufficient-balance (err u112))

;; Minimum inactivity period (blocks) - ~30 days with 10 min blocks
(define-constant min-inactivity-period u4320)

;; Data Variables
(define-data-var will-nonce uint u0)

;; Data Maps
(define-map wills
  { will-id: uint }
  {
    owner: principal,
    inactivity-period: uint,
    last-active: uint,
    total-balance: uint,
    executed: bool,
    active: bool
  }
)

(define-map beneficiaries
  { will-id: uint, beneficiary: principal }
  { percentage: uint, claimed: bool }
)

(define-map will-beneficiary-list
  { will-id: uint, index: uint }
  { beneficiary: principal }
)

(define-map beneficiary-count
  { will-id: uint }
  { count: uint }
)

(define-map owner-will
  { owner: principal }
  { will-id: uint }
)

;; Read-only functions
(define-read-only (get-will (will-id uint))
  (map-get? wills { will-id: will-id })
)

(define-read-only (get-beneficiary (will-id uint) (beneficiary principal))
  (map-get? beneficiaries { will-id: will-id, beneficiary: beneficiary })
)

(define-read-only (get-owner-will (owner principal))
  (map-get? owner-will { owner: owner })
)

(define-read-only (get-will-nonce)
  (ok (var-get will-nonce))
)

(define-read-only (is-will-ready-to-execute (will-id uint))
  (match (map-get? wills { will-id: will-id })
    will-data
      (ok (and
        (get active will-data)
        (not (get executed will-data))
        (>= (- stacks-block-height (get last-active will-data)) (get inactivity-period will-data))
      ))
    (err err-not-found)
  )
)

(define-read-only (get-will-status (will-id uint))
  (match (map-get? wills { will-id: will-id })
    will-data
      (let (
        (blocks-since-active (- stacks-block-height (get last-active will-data)))
      )
        (ok {
          owner: (get owner will-data),
          active: (get active will-data),
          executed: (get executed will-data),
          last-active: (get last-active will-data),
          blocks-since-active: blocks-since-active,
          inactivity-period: (get inactivity-period will-data),
          ready-to-execute: (>= blocks-since-active (get inactivity-period will-data)),
          total-balance: (get total-balance will-data)
        })
      )
    (err err-not-found)
  )
)

(define-read-only (get-beneficiary-allocation (will-id uint) (beneficiary principal))
  (match (map-get? beneficiaries { will-id: will-id, beneficiary: beneficiary })
    beneficiary-data
      (match (map-get? wills { will-id: will-id })
        will-data
          (ok {
            percentage: (get percentage beneficiary-data),
            amount: (/ (* (get total-balance will-data) (get percentage beneficiary-data)) u100),
            claimed: (get claimed beneficiary-data)
          })
        (err err-not-found)
      )
    (err err-invalid-beneficiary)
  )
)

(define-read-only (can-check-in (will-id uint) (caller principal))
  (match (map-get? wills { will-id: will-id })
    will-data
      (ok (and
        (is-eq caller (get owner will-data))
        (get active will-data)
        (not (get executed will-data))
      ))
    (err err-not-found)
  )
)

;; Private functions
(define-private (validate-percentages (will-id uint) (beneficiary-list (list 10 principal)))
  (let (
    (total-percentage (fold calculate-total-percentage beneficiary-list u0))
  )
    (asserts! (is-eq total-percentage u100) err-invalid-percentage)
    (ok true)
  )
)

(define-private (calculate-total-percentage (beneficiary principal) (sum uint))
  (match (map-get? beneficiaries { will-id: u0, beneficiary: beneficiary })
    beneficiary-data (+ sum (get percentage beneficiary-data))
    sum
  )
)

;; Public functions
(define-public (create-will (inactivity-period uint) (beneficiary-list (list 10 { beneficiary: principal, percentage: uint })))
  (let (
    (will-id (var-get will-nonce))
    (total-percentage (fold sum-percentages beneficiary-list u0))
  )
    (asserts! (is-none (map-get? owner-will { owner: tx-sender })) err-already-exists)
    (asserts! (>= inactivity-period min-inactivity-period) err-invalid-period)
    (asserts! (> (len beneficiary-list) u0) err-invalid-beneficiaries)
    (asserts! (is-eq total-percentage u100) err-invalid-percentage)
    
    ;; Create will
    (map-set wills
      { will-id: will-id }
      {
        owner: tx-sender,
        inactivity-period: inactivity-period,
        last-active: stacks-block-height,
        total-balance: u0,
        executed: false,
        active: true
      }
    )
    
    ;; Set owner mapping
    (map-set owner-will
      { owner: tx-sender }
      { will-id: will-id }
    )
    
    ;; Add beneficiaries
    (map add-beneficiary-to-will beneficiary-list)
    
    (var-set will-nonce (+ will-id u1))
    (ok will-id)
  )
)

(define-private (sum-percentages (beneficiary-data { beneficiary: principal, percentage: uint }) (sum uint))
  (+ sum (get percentage beneficiary-data))
)

(define-private (add-beneficiary-to-will (beneficiary-data { beneficiary: principal, percentage: uint }))
  (let (
    (will-id (- (var-get will-nonce) u0))
  )
    (map-set beneficiaries
      { will-id: will-id, beneficiary: (get beneficiary beneficiary-data) }
      { percentage: (get percentage beneficiary-data), claimed: false }
    )
    true
  )
)

(define-public (deposit-to-will (will-id uint) (amount uint))
  (let (
    (will-data (unwrap! (map-get? wills { will-id: will-id }) err-not-found))
  )
    (asserts! (is-eq tx-sender (get owner will-data)) err-unauthorized)
    (asserts! (get active will-data) err-will-executed)
    (asserts! (not (get executed will-data)) err-will-executed)
    (asserts! (> amount u0) err-invalid-amount)
    
    ;; Transfer STX to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    ;; Update will balance and last active
    (map-set wills
      { will-id: will-id }
      (merge will-data {
        total-balance: (+ (get total-balance will-data) amount),
        last-active: stacks-block-height
      })
    )
    
    (ok true)
  )
)

(define-public (check-in (will-id uint))
  (let (
    (will-data (unwrap! (map-get? wills { will-id: will-id }) err-not-found))
  )
    (asserts! (is-eq tx-sender (get owner will-data)) err-unauthorized)
    (asserts! (get active will-data) err-will-executed)
    (asserts! (not (get executed will-data)) err-will-executed)
    
    ;; Update last active timestamp
    (map-set wills
      { will-id: will-id }
      (merge will-data { last-active: stacks-block-height })
    )
    
    (ok stacks-block-height)
  )
)

(define-public (execute-will (will-id uint) (beneficiary principal))
  (let (
    (will-data (unwrap! (map-get? wills { will-id: will-id }) err-not-found))
    (beneficiary-data (unwrap! (map-get? beneficiaries { will-id: will-id, beneficiary: beneficiary }) err-invalid-beneficiary))
    (blocks-inactive (- stacks-block-height (get last-active will-data)))
  )
    (asserts! (get active will-data) err-will-executed)
    (asserts! (not (get executed will-data)) err-will-executed)
    (asserts! (>= blocks-inactive (get inactivity-period will-data)) err-still-active)
    (asserts! (not (get claimed beneficiary-data)) err-already-exists)
    (asserts! (> (get total-balance will-data) u0) err-insufficient-balance)
    
    (let (
      (beneficiary-amount (/ (* (get total-balance will-data) (get percentage beneficiary-data)) u100))
    )
      ;; Mark beneficiary as claimed
      (map-set beneficiaries
        { will-id: will-id, beneficiary: beneficiary }
        (merge beneficiary-data { claimed: true })
      )
      
      ;; Transfer to beneficiary
      (try! (as-contract (stx-transfer? beneficiary-amount tx-sender beneficiary)))
      
      (ok beneficiary-amount)
    )
  )
)

(define-public (revoke-will (will-id uint))
  (let (
    (will-data (unwrap! (map-get? wills { will-id: will-id }) err-not-found))
  )
    (asserts! (is-eq tx-sender (get owner will-data)) err-unauthorized)
    (asserts! (get active will-data) err-will-executed)
    (asserts! (not (get executed will-data)) err-will-executed)
    
    ;; Return balance to owner if any
    (if (> (get total-balance will-data) u0)
      (try! (as-contract (stx-transfer? (get total-balance will-data) tx-sender (get owner will-data))))
      true
    )
    
    ;; Deactivate will
    (map-set wills
      { will-id: will-id }
      (merge will-data { active: false, total-balance: u0 })
    )
    
    (ok true)
  )
)

(define-public (update-inactivity-period (will-id uint) (new-period uint))
  (let (
    (will-data (unwrap! (map-get? wills { will-id: will-id }) err-not-found))
  )
    (asserts! (is-eq tx-sender (get owner will-data)) err-unauthorized)
    (asserts! (get active will-data) err-will-executed)
    (asserts! (not (get executed will-data)) err-will-executed)
    (asserts! (>= new-period min-inactivity-period) err-invalid-period)
    
    ;; Update period and reset last active
    (map-set wills
      { will-id: will-id }
      (merge will-data {
        inactivity-period: new-period,
        last-active: stacks-block-height
      })
    )
    
    (ok true)
  )
)



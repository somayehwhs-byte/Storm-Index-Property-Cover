;; Index Payouts Contract
;; Payout curves by index severity and asset class
;; This contract calculates and processes automated payouts based on weather data and asset classifications

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u300))
(define-constant err-not-authorized (err u301))
(define-constant err-invalid-data (err u302))
(define-constant err-policy-not-found (err u303))
(define-constant err-already-claimed (err u304))
(define-constant err-insufficient-funds (err u305))
(define-constant err-policy-expired (err u306))

;; Severity Level Constants
(define-constant severity-low u1)
(define-constant severity-medium u2)
(define-constant severity-high u3)
(define-constant severity-extreme u4)

;; Payout Percentage Constants (in basis points, 10000 = 100%)
(define-constant payout-low u2500)      ;; 25%
(define-constant payout-medium u5000)   ;; 50%
(define-constant payout-high u7500)     ;; 75%
(define-constant payout-extreme u10000) ;; 100%

;; Threshold Constants
(define-constant hail-threshold-low u10)      ;; 10mm
(define-constant hail-threshold-medium u25)   ;; 25mm
(define-constant hail-threshold-high u50)     ;; 50mm
(define-constant hail-threshold-extreme u75)  ;; 75mm

(define-constant wind-threshold-low u80)      ;; 80 km/h
(define-constant wind-threshold-medium u120)  ;; 120 km/h
(define-constant wind-threshold-high u160)    ;; 160 km/h
(define-constant wind-threshold-extreme u200) ;; 200 km/h

;; Data Variables
(define-data-var policy-nonce uint u0)
(define-data-var contract-balance uint u0)

;; Data Maps
(define-map policies
  uint
  {
    policy-id: uint,
    asset-id: uint,
    policyholder: principal,
    coverage-amount: uint,
    premium-paid: uint,
    start-block: uint,
    end-block: uint,
    is-active: bool
  }
)

(define-map claims
  uint
  {
    claim-id: uint,
    policy-id: uint,
    weather-event-id: uint,
    claimer: principal,
    severity-level: uint,
    payout-amount: uint,
    claim-block: uint,
    is-paid: bool
  }
)

(define-map policyholder-policies
  principal
  (list 50 uint)
)

(define-map policy-claims
  uint
  (list 20 uint)
)

;; Policy Management Functions

(define-public (create-policy
  (asset-id uint)
  (coverage-amount uint)
  (premium-amount uint)
  (duration-blocks uint)
)
  (let
    (
      (policy-id (+ (var-get policy-nonce) u1))
      (holder tx-sender)
    )
    (asserts! (> coverage-amount u0) err-invalid-data)
    (asserts! (> premium-amount u0) err-invalid-data)
    (asserts! (> duration-blocks u0) err-invalid-data)
    
    (try! (stx-transfer? premium-amount tx-sender (as-contract tx-sender)))
    
    (map-set policies policy-id {
      policy-id: policy-id,
      asset-id: asset-id,
      policyholder: holder,
      coverage-amount: coverage-amount,
      premium-paid: premium-amount,
      start-block: stacks-block-height,
      end-block: (+ stacks-block-height duration-blocks),
      is-active: true
    })
    
    (let
      (
        (holder-policies (default-to (list) (map-get? policyholder-policies holder)))
      )
      (map-set policyholder-policies holder (unwrap-panic (as-max-len? (append holder-policies policy-id) u50)))
    )
    
    (var-set policy-nonce policy-id)
    (var-set contract-balance (+ (var-get contract-balance) premium-amount))
    (ok policy-id)
  )
)

(define-public (cancel-policy (policy-id uint))
  (let
    (
      (policy (unwrap! (map-get? policies policy-id) err-policy-not-found))
    )
    (asserts! (is-eq tx-sender (get policyholder policy)) err-not-authorized)
    (asserts! (get is-active policy) err-policy-not-found)
    
    (ok (map-set policies policy-id (merge policy { is-active: false })))
  )
)

;; Payout Calculation Functions

(define-public (submit-claim
  (policy-id uint)
  (weather-event-id uint)
  (hail-size uint)
  (wind-speed uint)
)
  (let
    (
      (policy (unwrap! (map-get? policies policy-id) err-policy-not-found))
      (claim-id (+ (var-get policy-nonce) u1))
      (severity (calculate-severity hail-size wind-speed))
      (payout (calculate-payout (get coverage-amount policy) severity))
    )
    (asserts! (get is-active policy) err-policy-not-found)
    (asserts! (is-eq tx-sender (get policyholder policy)) err-not-authorized)
    (asserts! (>= stacks-block-height (get start-block policy)) err-invalid-data)
    (asserts! (<= stacks-block-height (get end-block policy)) err-policy-expired)
    (asserts! (>= (var-get contract-balance) payout) err-insufficient-funds)
    
    (map-set claims claim-id {
      claim-id: claim-id,
      policy-id: policy-id,
      weather-event-id: weather-event-id,
      claimer: tx-sender,
      severity-level: severity,
      payout-amount: payout,
      claim-block: stacks-block-height,
      is-paid: false
    })
    
    (let
      (
        (policy-claim-list (default-to (list) (map-get? policy-claims policy-id)))
      )
      (map-set policy-claims policy-id (unwrap-panic (as-max-len? (append policy-claim-list claim-id) u20)))
    )
    
    (ok claim-id)
  )
)

(define-public (process-payout (claim-id uint))
  (let
    (
      (claim (unwrap! (map-get? claims claim-id) err-policy-not-found))
      (policy (unwrap! (map-get? policies (get policy-id claim)) err-policy-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get claimer claim))) err-not-authorized)
    (asserts! (not (get is-paid claim)) err-already-claimed)
    (asserts! (>= (var-get contract-balance) (get payout-amount claim)) err-insufficient-funds)
    
    (try! (as-contract (stx-transfer? (get payout-amount claim) tx-sender (get claimer claim))))
    
    (map-set claims claim-id (merge claim { is-paid: true }))
    (var-set contract-balance (- (var-get contract-balance) (get payout-amount claim)))
    
    (ok (get payout-amount claim))
  )
)

;; Read-Only Functions

(define-read-only (get-policy (policy-id uint))
  (map-get? policies policy-id)
)

(define-read-only (get-claim (claim-id uint))
  (map-get? claims claim-id)
)

(define-read-only (get-policyholder-policies (holder principal))
  (map-get? policyholder-policies holder)
)

(define-read-only (get-policy-claims (policy-id uint))
  (map-get? policy-claims policy-id)
)

(define-read-only (get-contract-balance)
  (var-get contract-balance)
)

(define-read-only (calculate-severity (hail-size uint) (wind-speed uint))
  (if (or (>= hail-size hail-threshold-extreme) (>= wind-speed wind-threshold-extreme))
    severity-extreme
    (if (or (>= hail-size hail-threshold-high) (>= wind-speed wind-threshold-high))
      severity-high
      (if (or (>= hail-size hail-threshold-medium) (>= wind-speed wind-threshold-medium))
        severity-medium
        (if (or (>= hail-size hail-threshold-low) (>= wind-speed wind-threshold-low))
          severity-low
          u0
        )
      )
    )
  )
)

(define-read-only (calculate-payout (coverage-amount uint) (severity uint))
  (let
    (
      (payout-percentage 
        (if (is-eq severity severity-extreme)
          payout-extreme
          (if (is-eq severity severity-high)
            payout-high
            (if (is-eq severity severity-medium)
              payout-medium
              (if (is-eq severity severity-low)
                payout-low
                u0
              )
            )
          )
        )
      )
    )
    (/ (* coverage-amount payout-percentage) u10000)
  )
)

(define-read-only (estimate-payout (coverage-amount uint) (hail-size uint) (wind-speed uint))
  (let
    (
      (severity (calculate-severity hail-size wind-speed))
    )
    (ok {
      severity-level: severity,
      estimated-payout: (calculate-payout coverage-amount severity)
    })
  )
)

(define-read-only (is-policy-active (policy-id uint))
  (match (map-get? policies policy-id)
    policy (and (get is-active policy) 
                (>= stacks-block-height (get start-block policy)) 
                (<= stacks-block-height (get end-block policy)))
    false
  )
)

;; Admin Functions

(define-public (fund-contract (amount uint))
  (begin
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set contract-balance (+ (var-get contract-balance) amount))
    (ok true)
  )
)

(define-public (withdraw-funds (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (>= (var-get contract-balance) amount) err-insufficient-funds)
    (try! (as-contract (stx-transfer? amount tx-sender contract-owner)))
    (var-set contract-balance (- (var-get contract-balance) amount))
    (ok true)
  )
)

;; title: index-payouts
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;


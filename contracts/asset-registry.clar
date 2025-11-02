;; Asset Registry Contract
;; Registers barns, pivots, and panels with valuations
;; This contract manages the registration and tracking of insurable farm assets

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-authorized (err u201))
(define-constant err-invalid-data (err u202))
(define-constant err-asset-not-found (err u203))
(define-constant err-asset-exists (err u204))
(define-constant err-invalid-asset-type (err u205))

;; Asset Type Constants
(define-constant asset-type-barn u1)
(define-constant asset-type-pivot u2)
(define-constant asset-type-panel u3)

;; Data Variables
(define-data-var asset-nonce uint u0)

;; Data Maps
(define-map assets
  uint
  {
    asset-id: uint,
    owner: principal,
    asset-type: uint,
    asset-name: (string-ascii 50),
    latitude: int,
    longitude: int,
    valuation: uint,
    replacement-cost: uint,
    registration-date: uint,
    is-active: bool
  }
)

(define-map owner-assets
  principal
  (list 100 uint)
)

(define-map location-assets
  { latitude: int, longitude: int }
  (list 50 uint)
)

(define-map asset-metadata
  uint
  {
    description: (string-ascii 200),
    construction-year: uint,
    square-footage: uint,
    material-type: (string-ascii 30)
  }
)

;; Asset Registration Functions

(define-public (register-asset
  (asset-type uint)
  (asset-name (string-ascii 50))
  (latitude int)
  (longitude int)
  (valuation uint)
  (replacement-cost uint)
)
  (let
    (
      (asset-id (+ (var-get asset-nonce) u1))
      (owner tx-sender)
    )
    (asserts! (or (is-eq asset-type asset-type-barn) 
                  (is-eq asset-type asset-type-pivot) 
                  (is-eq asset-type asset-type-panel)) err-invalid-asset-type)
    (asserts! (and (>= latitude (* -90 1000000)) (<= latitude (* 90 1000000))) err-invalid-data)
    (asserts! (and (>= longitude (* -180 1000000)) (<= longitude (* 180 1000000))) err-invalid-data)
    (asserts! (> valuation u0) err-invalid-data)
    (asserts! (> replacement-cost u0) err-invalid-data)
    (asserts! (> (len asset-name) u0) err-invalid-data)
    
    (map-set assets asset-id {
      asset-id: asset-id,
      owner: owner,
      asset-type: asset-type,
      asset-name: asset-name,
      latitude: latitude,
      longitude: longitude,
      valuation: valuation,
      replacement-cost: replacement-cost,
      registration-date: stacks-block-height,
      is-active: true
    })
    
    (let
      (
        (owner-asset-list (default-to (list) (map-get? owner-assets owner)))
        (location-key { latitude: latitude, longitude: longitude })
        (location-asset-list (default-to (list) (map-get? location-assets location-key)))
      )
      (map-set owner-assets owner (unwrap-panic (as-max-len? (append owner-asset-list asset-id) u100)))
      (map-set location-assets location-key (unwrap-panic (as-max-len? (append location-asset-list asset-id) u50)))
    )
    
    (var-set asset-nonce asset-id)
    (ok asset-id)
  )
)

(define-public (update-asset-valuation (asset-id uint) (new-valuation uint) (new-replacement-cost uint))
  (let
    (
      (asset (unwrap! (map-get? assets asset-id) err-asset-not-found))
    )
    (asserts! (is-eq tx-sender (get owner asset)) err-not-authorized)
    (asserts! (> new-valuation u0) err-invalid-data)
    (asserts! (> new-replacement-cost u0) err-invalid-data)
    
    (ok (map-set assets asset-id (merge asset {
      valuation: new-valuation,
      replacement-cost: new-replacement-cost
    })))
  )
)

(define-public (deactivate-asset (asset-id uint))
  (let
    (
      (asset (unwrap! (map-get? assets asset-id) err-asset-not-found))
    )
    (asserts! (is-eq tx-sender (get owner asset)) err-not-authorized)
    
    (ok (map-set assets asset-id (merge asset { is-active: false })))
  )
)

(define-public (reactivate-asset (asset-id uint))
  (let
    (
      (asset (unwrap! (map-get? assets asset-id) err-asset-not-found))
    )
    (asserts! (is-eq tx-sender (get owner asset)) err-not-authorized)
    
    (ok (map-set assets asset-id (merge asset { is-active: true })))
  )
)

(define-public (set-asset-metadata
  (asset-id uint)
  (description (string-ascii 200))
  (construction-year uint)
  (square-footage uint)
  (material-type (string-ascii 30))
)
  (let
    (
      (asset (unwrap! (map-get? assets asset-id) err-asset-not-found))
    )
    (asserts! (is-eq tx-sender (get owner asset)) err-not-authorized)
    (asserts! (> construction-year u1900) err-invalid-data)
    (asserts! (> square-footage u0) err-invalid-data)
    
    (ok (map-set asset-metadata asset-id {
      description: description,
      construction-year: construction-year,
      square-footage: square-footage,
      material-type: material-type
    }))
  )
)

;; Read-Only Functions

(define-read-only (get-asset (asset-id uint))
  (map-get? assets asset-id)
)

(define-read-only (get-asset-metadata (asset-id uint))
  (map-get? asset-metadata asset-id)
)

(define-read-only (get-owner-assets (owner principal))
  (map-get? owner-assets owner)
)

(define-read-only (get-assets-by-location (latitude int) (longitude int))
  (map-get? location-assets { latitude: latitude, longitude: longitude })
)

(define-read-only (get-asset-nonce)
  (var-get asset-nonce)
)

(define-read-only (is-asset-active (asset-id uint))
  (match (map-get? assets asset-id)
    asset (some (get is-active asset))
    none
  )
)

(define-read-only (get-asset-value (asset-id uint))
  (match (map-get? assets asset-id)
    asset (some (get valuation asset))
    none
  )
)

(define-read-only (get-replacement-cost (asset-id uint))
  (match (map-get? assets asset-id)
    asset (some (get replacement-cost asset))
    none
  )
)

(define-read-only (get-total-portfolio-value (owner principal))
  (let
    (
      (asset-list (default-to (list) (map-get? owner-assets owner)))
    )
    (ok {
      total-value: (fold sum-asset-values asset-list u0),
      asset-count: (len asset-list)
    })
  )
)

(define-read-only (get-assets-by-type (owner principal) (target-type uint))
  (let
    (
      (asset-list (default-to (list) (map-get? owner-assets owner)))
    )
    (ok (fold filter-by-type asset-list (list)))
  )
)

(define-private (filter-by-type (asset-id uint) (acc (list 100 uint)))
  (match (map-get? assets asset-id)
    asset (if (is-eq (get asset-type asset) u1)
            (unwrap-panic (as-max-len? (append acc asset-id) u100))
            acc)
    acc
  )
)

;; Private Helper Functions

(define-private (sum-asset-values (asset-id uint) (current-sum uint))
  (match (map-get? assets asset-id)
    asset (if (get is-active asset)
            (+ current-sum (get valuation asset))
            current-sum)
    current-sum
  )
)

(define-private (check-asset-type (asset-id uint) (target-type uint))
  (match (map-get? assets asset-id)
    asset (is-eq (get asset-type asset) target-type)
    false
  )
)

;; title: asset-registry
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


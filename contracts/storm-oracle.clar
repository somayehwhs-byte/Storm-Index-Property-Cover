;; Storm Oracle Contract
;; Hail size and wind speed feeds from radar networks
;; This contract manages weather data submissions from authorized oracle operators

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-data (err u102))
(define-constant err-event-not-found (err u103))
(define-constant err-already-exists (err u104))

;; Data Variables
(define-data-var event-nonce uint u0)

;; Data Maps
(define-map authorized-oracles principal bool)

(define-map weather-events
  uint
  {
    event-id: uint,
    oracle: principal,
    latitude: int,
    longitude: int,
    hail-size-mm: uint,
    wind-speed-kmh: uint,
    timestamp: uint,
    block-height: uint
  }
)

(define-map location-events
  { latitude: int, longitude: int }
  (list 100 uint)
)

;; Authorization Functions

(define-public (add-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-oracles oracle true))
  )
)

(define-public (remove-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-delete authorized-oracles oracle))
  )
)

(define-read-only (is-authorized-oracle (oracle principal))
  (default-to false (map-get? authorized-oracles oracle))
)

;; Weather Data Submission Functions

(define-public (submit-weather-event
  (latitude int)
  (longitude int)
  (hail-size-mm uint)
  (wind-speed-kmh uint)
  (timestamp uint)
)
  (let
    (
      (event-id (+ (var-get event-nonce) u1))
      (caller tx-sender)
    )
    (asserts! (or (is-eq caller contract-owner) (is-authorized-oracle caller)) err-not-authorized)
    (asserts! (and (>= latitude (* -90 1000000)) (<= latitude (* 90 1000000))) err-invalid-data)
    (asserts! (and (>= longitude (* -180 1000000)) (<= longitude (* 180 1000000))) err-invalid-data)
    (asserts! (<= hail-size-mm u500) err-invalid-data)
    (asserts! (<= wind-speed-kmh u500) err-invalid-data)
    (asserts! (> timestamp u0) err-invalid-data)
    
    (map-set weather-events event-id {
      event-id: event-id,
      oracle: caller,
      latitude: latitude,
      longitude: longitude,
      hail-size-mm: hail-size-mm,
      wind-speed-kmh: wind-speed-kmh,
      timestamp: timestamp,
      block-height: stacks-block-height
    })
    
    (let
      (
        (location-key { latitude: latitude, longitude: longitude })
        (existing-events (default-to (list) (map-get? location-events location-key)))
      )
      (map-set location-events location-key (unwrap-panic (as-max-len? (append existing-events event-id) u100)))
    )
    
    (var-set event-nonce event-id)
    (ok event-id)
  )
)

(define-public (update-weather-event
  (event-id uint)
  (hail-size-mm uint)
  (wind-speed-kmh uint)
)
  (let
    (
      (event (unwrap! (map-get? weather-events event-id) err-event-not-found))
      (caller tx-sender)
    )
    (asserts! (or (is-eq caller contract-owner) (is-eq caller (get oracle event))) err-not-authorized)
    (asserts! (<= hail-size-mm u500) err-invalid-data)
    (asserts! (<= wind-speed-kmh u500) err-invalid-data)
    
    (ok (map-set weather-events event-id (merge event {
      hail-size-mm: hail-size-mm,
      wind-speed-kmh: wind-speed-kmh
    })))
  )
)

;; Read-Only Functions

(define-read-only (get-weather-event (event-id uint))
  (map-get? weather-events event-id)
)

(define-read-only (get-events-by-location (latitude int) (longitude int))
  (map-get? location-events { latitude: latitude, longitude: longitude })
)

(define-read-only (get-event-nonce)
  (var-get event-nonce)
)

(define-read-only (get-hail-size (event-id uint))
  (match (map-get? weather-events event-id)
    event (some (get hail-size-mm event))
    none
  )
)

(define-read-only (get-wind-speed (event-id uint))
  (match (map-get? weather-events event-id)
    event (some (get wind-speed-kmh event))
    none
  )
)

(define-read-only (check-severity-threshold (event-id uint) (hail-threshold uint) (wind-threshold uint))
  (match (map-get? weather-events event-id)
    event 
      (ok {
        hail-exceeds: (>= (get hail-size-mm event) hail-threshold),
        wind-exceeds: (>= (get wind-speed-kmh event) wind-threshold),
        both-exceed: (and (>= (get hail-size-mm event) hail-threshold) (>= (get wind-speed-kmh event) wind-threshold))
      })
    err-event-not-found
  )
)

(define-read-only (get-max-severity-in-area
  (latitude int)
  (longitude int)
  (radius-degrees int)
)
  (let
    (
      (events (default-to (list) (map-get? location-events { latitude: latitude, longitude: longitude })))
    )
    (ok {
      max-hail: (fold find-max-hail events u0),
      max-wind: (fold find-max-wind events u0),
      event-count: (len events)
    })
  )
)

;; Private Helper Functions

(define-private (find-max-hail (event-id uint) (current-max uint))
  (match (map-get? weather-events event-id)
    event (if (> (get hail-size-mm event) current-max)
            (get hail-size-mm event)
            current-max)
    current-max
  )
)

(define-private (find-max-wind (event-id uint) (current-max uint))
  (match (map-get? weather-events event-id)
    event (if (> (get wind-speed-kmh event) current-max)
            (get wind-speed-kmh event)
            current-max)
    current-max
  )
)

;; Initialize contract owner as authorized oracle
(map-set authorized-oracles contract-owner true)

;; title: storm-oracle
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


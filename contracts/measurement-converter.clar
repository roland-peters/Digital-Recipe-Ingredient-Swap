;; Measurement Conversion Utility
;; Handles common cooking measurement conversions

(define-constant ERR-INVALID-UNIT (err u400))
(define-constant ERR-INVALID-CONVERSION (err u402))

;; Base unit conversion rates (to grams for weight, ml for volume)
(define-map weight-conversions (string-ascii 20) uint)
(define-map volume-conversions (string-ascii 20) uint)

;; Initialize conversion rates
(map-set weight-conversions "g" u1)
(map-set weight-conversions "kg" u1000)
(map-set weight-conversions "oz" u28)
(map-set weight-conversions "lb" u454)
(map-set weight-conversions "cup-flour" u125)
(map-set weight-conversions "cup-sugar" u200)

(map-set volume-conversions "ml" u1)
(map-set volume-conversions "l" u1000)
(map-set volume-conversions "cup" u240)
(map-set volume-conversions "tbsp" u15)
(map-set volume-conversions "tsp" u5)
(map-set volume-conversions "fl-oz" u30)

;; Convert between units of same type
(define-read-only (convert-weight (from-unit (string-ascii 20)) (to-unit (string-ascii 20)) (quantity uint))
  (match (map-get? weight-conversions from-unit)
    from-rate
    (match (map-get? weight-conversions to-unit)
      to-rate
      (ok (/ (* quantity from-rate) to-rate))
      ERR-INVALID-UNIT)
    ERR-INVALID-UNIT))

(define-read-only (convert-volume (from-unit (string-ascii 20)) (to-unit (string-ascii 20)) (quantity uint))
  (match (map-get? volume-conversions from-unit)
    from-rate
    (match (map-get? volume-conversions to-unit)
      to-rate
      (ok (/ (* quantity from-rate) to-rate))
      ERR-INVALID-UNIT)
    ERR-INVALID-UNIT))

;; Check if units are compatible
(define-read-only (units-compatible (unit1 (string-ascii 20)) (unit2 (string-ascii 20)))
  (or
    (and (is-some (map-get? weight-conversions unit1)) (is-some (map-get? weight-conversions unit2)))
    (and (is-some (map-get? volume-conversions unit1)) (is-some (map-get? volume-conversions unit2)))))

;; Get conversion rate between compatible units
(define-read-only (get-conversion-rate (from-unit (string-ascii 20)) (to-unit (string-ascii 20)))
  (if (is-some (map-get? weight-conversions from-unit))
    (convert-weight from-unit to-unit u1)
    (convert-volume from-unit to-unit u1)))

;; Digital Recipe Ingredient Exchange
;; Core functionality for ingredient swap requests and tracking

(define-constant ERR-NOT-FOUND (err u404))
(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-EXPIRED (err u410))

;; Data structures
(define-map ingredient-requests
  { request-id: uint }
  {
    requester: principal,
    ingredient: (string-ascii 50),
    quantity: uint,
    unit: (string-ascii 20),
    expiry-block: uint,
    fulfilled: bool,
    fulfiller: (optional principal)
  })

(define-map user-ingredients
  { owner: principal, ingredient: (string-ascii 50) }
  {
    quantity: uint,
    unit: (string-ascii 20),
    expiry-block: uint
  })

(define-data-var next-request-id uint u1)

;; Create ingredient swap request
(define-public (create-request (ingredient (string-ascii 50)) (quantity uint) (unit (string-ascii 20)) (expiry-blocks uint))
  (let ((request-id (var-get next-request-id)))
    (map-set ingredient-requests
      { request-id: request-id }
      {
        requester: tx-sender,
        ingredient: ingredient,
        quantity: quantity,
        unit: unit,
        expiry-block: (+ stacks-block-height expiry-blocks),
        fulfilled: false,
        fulfiller: none
      })
    (var-set next-request-id (+ request-id u1))
    (ok request-id)))

;; Add ingredient to personal inventory
(define-public (add-ingredient (ingredient (string-ascii 50)) (quantity uint) (unit (string-ascii 20)) (expiry-blocks uint))
  (ok (map-set user-ingredients
    { owner: tx-sender, ingredient: ingredient }
    {
      quantity: quantity,
      unit: unit,
      expiry-block: (+ stacks-block-height expiry-blocks)
    })))

;; Fulfill ingredient request
(define-public (fulfill-request (request-id uint))
  (match (map-get? ingredient-requests { request-id: request-id })
    request-data
    (if (and
          (not (get fulfilled request-data))
          (< stacks-block-height (get expiry-block request-data))
          (not (is-eq tx-sender (get requester request-data))))
        (begin
          (map-set ingredient-requests
            { request-id: request-id }
            (merge request-data { fulfilled: true, fulfiller: (some tx-sender) }))
          (ok true))
        ERR-UNAUTHORIZED)
    ERR-NOT-FOUND))

;; Read-only functions
(define-read-only (get-request (request-id uint))
  (map-get? ingredient-requests { request-id: request-id }))

(define-read-only (get-user-ingredient (owner principal) (ingredient (string-ascii 50)))
  (map-get? user-ingredients { owner: owner, ingredient: ingredient }))

(define-read-only (is-request-active (request-id uint))
  (match (map-get? ingredient-requests { request-id: request-id })
    request-data
    (and
      (not (get fulfilled request-data))
      (< stacks-block-height (get expiry-block request-data)))
    false))

(define-read-only (get-current-block)
  stacks-block-height)

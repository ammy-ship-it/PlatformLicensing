;; Platform Licensing System - Production Ready
;; Manages software and platform licenses

(define-constant ERR-UNAUTHORIZED u1)
(define-constant ERR-INVALID-LICENSE u2)
(define-constant ERR-EXPIRED-LICENSE u3)
(define-constant ERR-TRANSFER-FAILED u4)
(define-constant ERR-NO-LICENSE u5)

(define-data-var contract-owner principal tx-sender)
(define-data-var license-counter uint u0)

(define-constant STARTER-PRICE u50000000)
(define-constant PROFESSIONAL-PRICE u200000000)
(define-constant ENTERPRISE-PRICE u500000000)

(define-map licenses uint {
  owner: principal,
  tier: uint,
  expiration: uint,
  created-at: uint,
  price-paid: uint
})

(define-map user-licenses principal (list 10 uint))

;; Purchase license
(define-public (purchase-license (tier uint))
  (let ((price (if (is-eq tier u1) STARTER-PRICE (if (is-eq tier u2) PROFESSIONAL-PRICE (if (is-eq tier u3) ENTERPRISE-PRICE u0))))
        (license-id (var-get license-counter))
        (duration (if (is-eq tier u1) u26280 (if (is-eq tier u2) u52560 (if (is-eq tier u3) u105120 u0))))
        (expiration (+ stacks-block-height duration)))
    (begin
      (asserts! (> price u0) (err ERR-INVALID-LICENSE))
      (asserts! (> duration u0) (err ERR-INVALID-LICENSE))
      (try! (stx-transfer? price tx-sender (as-contract tx-sender)))
      (map-set licenses license-id {
        owner: tx-sender,
        tier: tier,
        expiration: expiration,
        created-at: stacks-block-height,
        price-paid: price
      })
      (var-set license-counter (+ license-id u1))
      (ok license-id))))

;; Renew license
(define-public (renew-license (license-id uint))
  (let ((license (map-get? licenses license-id))
        (tier (get tier (unwrap-panic license)))
        (price (if (is-eq tier u1) STARTER-PRICE (if (is-eq tier u2) PROFESSIONAL-PRICE (if (is-eq tier u3) ENTERPRISE-PRICE u0))))
        (duration (if (is-eq tier u1) u26280 (if (is-eq tier u2) u52560 (if (is-eq tier u3) u105120 u0)))))
    (begin
      (asserts! (is-some license) (err ERR-NO-LICENSE))
      (asserts! (is-eq tx-sender (get owner (unwrap-panic license))) (err ERR-UNAUTHORIZED))
      (try! (stx-transfer? price tx-sender (as-contract tx-sender)))
      (map-set licenses license-id {
        owner: tx-sender,
        tier: tier,
        expiration: (+ (get expiration (unwrap-panic license)) duration),
        created-at: (get created-at (unwrap-panic license)),
        price-paid: price
      })
      (ok true))))

;; Check license validity
(define-read-only (is-license-valid (license-id uint))
  (match (map-get? licenses license-id)
    some-license (>= (get expiration some-license) stacks-block-height)
    false))

;; Get license info
(define-read-only (get-license (license-id uint))
  (map-get? licenses license-id))

;; Revoke license
(define-public (revoke-license (license-id uint))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) (err ERR-UNAUTHORIZED))
    (map-delete licenses license-id)
    (ok true)))

;; Transfer ownership
(define-public (transfer-ownership (new-owner principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) (err ERR-UNAUTHORIZED))
    (var-set contract-owner new-owner)
    (ok true)))

;; Get owner
(define-read-only (get-owner)
  (var-get contract-owner))

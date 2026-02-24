;; StackSandbox - On-chain Clarity Playground Contract
;; Allows developers to register, run, and share Clarity experiments on Stacks testnet

;; ============================================================
;; CONSTANTS
;; ============================================================

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-SANDBOX-NOT-FOUND (err u101))
(define-constant ERR-SANDBOX-EXISTS (err u102))
(define-constant ERR-INVALID-INPUT (err u103))
(define-constant ERR-MAX-SANDBOXES-REACHED (err u104))
(define-constant ERR-ALREADY-STARRED (err u105))
(define-constant ERR-NOT-STARRED (err u106))

(define-constant MAX-SANDBOXES-PER-USER u10)
(define-constant MAX-TITLE-LENGTH u64)
(define-constant MAX-DESCRIPTION-LENGTH u256)

;; ============================================================
;; DATA MAPS & VARS
;; ============================================================

(define-data-var total-sandboxes uint u0)

(define-map sandboxes
  { sandbox-id: uint }
  {
    owner: principal,
    title: (string-utf8 64),
    description: (string-utf8 256),
    tags: (list 5 (string-ascii 32)),
    is-public: bool,
    star-count: uint,
    created-at: uint,
    updated-at: uint
  }
)

(define-map user-sandboxes
  { owner: principal, index: uint }
  { sandbox-id: uint }
)

(define-map user-sandbox-count
  { owner: principal }
  { count: uint }
)

(define-map stars
  { user: principal, sandbox-id: uint }
  { starred: bool }
)

;; ============================================================
;; PRIVATE HELPERS
;; ============================================================

(define-private (get-user-count (user principal))
  (default-to u0 (get count (map-get? user-sandbox-count { owner: user })))
)

(define-private (increment-user-count (user principal))
  (let ((current (get-user-count user)))
    (map-set user-sandbox-count { owner: user } { count: (+ current u1) })
  )
)

;; ============================================================
;; PUBLIC FUNCTIONS
;; ============================================================

(define-public (create-sandbox
    (title (string-utf8 64))
    (description (string-utf8 256))
    (tags (list 5 (string-ascii 32)))
    (is-public bool))
  (let (
    (sandbox-id (+ (var-get total-sandboxes) u1))
    (user-count (get-user-count tx-sender))
  )
    (asserts! (< user-count MAX-SANDBOXES-PER-USER) ERR-MAX-SANDBOXES-REACHED)
    (asserts! (> (len title) u0) ERR-INVALID-INPUT)

    (map-set sandboxes
      { sandbox-id: sandbox-id }
      {
        owner: tx-sender,
        title: title,
        description: description,
        tags: tags,
        is-public: is-public,
        star-count: u0,
        created-at: block-height,
        updated-at: block-height
      }
    )

    (map-set user-sandboxes
      { owner: tx-sender, index: user-count }
      { sandbox-id: sandbox-id }
    )

    (increment-user-count tx-sender)
    (var-set total-sandboxes sandbox-id)

    (ok sandbox-id)
  )
)

(define-public (update-sandbox
    (sandbox-id uint)
    (title (string-utf8 64))
    (description (string-utf8 256))
    (tags (list 5 (string-ascii 32)))
    (is-public bool))
  (let ((sandbox (unwrap! (map-get? sandboxes { sandbox-id: sandbox-id }) ERR-SANDBOX-NOT-FOUND)))
    (asserts! (is-eq (get owner sandbox) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> (len title) u0) ERR-INVALID-INPUT)

    (map-set sandboxes
      { sandbox-id: sandbox-id }
      (merge sandbox {
        title: title,
        description: description,
        tags: tags,
        is-public: is-public,
        updated-at: block-height
      })
    )
    (ok true)
  )
)

(define-public (delete-sandbox (sandbox-id uint))
  (let ((sandbox (unwrap! (map-get? sandboxes { sandbox-id: sandbox-id }) ERR-SANDBOX-NOT-FOUND)))
    (asserts!
      (or (is-eq (get owner sandbox) tx-sender) (is-eq tx-sender CONTRACT-OWNER))
      ERR-NOT-AUTHORIZED
    )
    (map-delete sandboxes { sandbox-id: sandbox-id })
    (ok true)
  )
)

(define-public (star-sandbox (sandbox-id uint))
  (let ((sandbox (unwrap! (map-get? sandboxes { sandbox-id: sandbox-id }) ERR-SANDBOX-NOT-FOUND)))
    (asserts! (get is-public sandbox) ERR-NOT-AUTHORIZED)
    (asserts!
      (not (default-to false (get starred (map-get? stars { user: tx-sender, sandbox-id: sandbox-id }))))
      ERR-ALREADY-STARRED
    )

    (map-set stars { user: tx-sender, sandbox-id: sandbox-id } { starred: true })
    (map-set sandboxes
      { sandbox-id: sandbox-id }
      (merge sandbox { star-count: (+ (get star-count sandbox) u1) })
    )
    (ok true)
  )
)

(define-public (unstar-sandbox (sandbox-id uint))
  (let ((sandbox (unwrap! (map-get? sandboxes { sandbox-id: sandbox-id }) ERR-SANDBOX-NOT-FOUND)))
    (asserts!
      (default-to false (get starred (map-get? stars { user: tx-sender, sandbox-id: sandbox-id })))
      ERR-NOT-STARRED
    )

    (map-set stars { user: tx-sender, sandbox-id: sandbox-id } { starred: false })
    (map-set sandboxes
      { sandbox-id: sandbox-id }
      (merge sandbox { star-count: (- (get star-count sandbox) u1) })
    )
    (ok true)
  )
)

;; ============================================================
;; READ-ONLY FUNCTIONS
;; ============================================================

(define-read-only (get-sandbox (sandbox-id uint))
  (let ((sandbox (map-get? sandboxes { sandbox-id: sandbox-id })))
    (match sandbox
      s (if (or (get is-public s) (is-eq (get owner s) tx-sender))
            (some s)
            none)
      none
    )
  )
)

(define-read-only (get-user-sandbox-at (owner principal) (index uint))
  (map-get? user-sandboxes { owner: owner, index: index })
)

(define-read-only (get-sandbox-count-for (owner principal))
  (get-user-count owner)
)

(define-read-only (get-total-sandboxes)
  (var-get total-sandboxes)
)

(define-read-only (has-starred (user principal) (sandbox-id uint))
  (default-to false (get starred (map-get? stars { user: user, sandbox-id: sandbox-id })))
)
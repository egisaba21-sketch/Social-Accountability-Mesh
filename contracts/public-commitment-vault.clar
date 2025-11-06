;; title: public-commitment-vault
;; version: 1.0.0
;; summary: Stakes habits publicly with optional financial consequences
;; description: This contract enables users to create public commitments with STX stakes,
;;              track progress, and enforce accountability through automated consequences.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-completed (err u103))
(define-constant err-already-failed (err u104))
(define-constant err-not-expired (err u105))
(define-constant err-invalid-amount (err u106))
(define-constant err-invalid-duration (err u107))
(define-constant err-transfer-failed (err u108))

;; Data Variables
(define-data-var commitment-nonce uint u0)
(define-data-var total-commitments-created uint u0)
(define-data-var total-commitments-completed uint u0)
(define-data-var total-commitments-failed uint u0)
(define-data-var total-stx-staked uint u0)

;; Data Maps
(define-map commitments
  uint
  {
    creator: principal,
    description: (string-ascii 256),
    stake-amount: uint,
    beneficiary: principal,
    created-at: uint,
    expires-at: uint,
    completed: bool,
    failed: bool,
    progress-updates: uint
  }
)

(define-map user-commitment-count principal uint)
(define-map user-completed-count principal uint)
(define-map user-failed-count principal uint)
(define-map user-total-staked principal uint)

;; Private Functions

(define-private (increment-commitment-nonce)
  (let ((current-nonce (var-get commitment-nonce)))
    (var-set commitment-nonce (+ current-nonce u1))
    current-nonce
  )
)

(define-private (update-user-stats (user principal) (stat-type (string-ascii 20)))
  (let (
    (current-count (default-to u0 (map-get? user-commitment-count user)))
    (current-completed (default-to u0 (map-get? user-completed-count user)))
    (current-failed (default-to u0 (map-get? user-failed-count user)))
  )
    (if (is-eq stat-type "create")
      (map-set user-commitment-count user (+ current-count u1))
      (if (is-eq stat-type "complete")
        (map-set user-completed-count user (+ current-completed u1))
        (if (is-eq stat-type "fail")
          (map-set user-failed-count user (+ current-failed u1))
          false
        )
      )
    )
    true
  )
)

;; Public Functions

(define-public (create-commitment 
  (duration uint) 
  (stake-amount uint) 
  (description (string-ascii 256))
  (beneficiary principal)
)
  (let (
    (commitment-id (increment-commitment-nonce))
    (current-block stacks-block-height)
    (expiration (+ current-block duration))
  )
    ;; Validations
    (asserts! (> duration u0) err-invalid-duration)
    (asserts! (> stake-amount u0) err-invalid-amount)
    
    ;; Transfer stake to contract
    (try! (stx-transfer? stake-amount tx-sender (as-contract tx-sender)))
    
    ;; Create commitment record
    (map-set commitments commitment-id {
      creator: tx-sender,
      description: description,
      stake-amount: stake-amount,
      beneficiary: beneficiary,
      created-at: current-block,
      expires-at: expiration,
      completed: false,
      failed: false,
      progress-updates: u0
    })
    
    ;; Update statistics
    (var-set total-commitments-created (+ (var-get total-commitments-created) u1))
    (var-set total-stx-staked (+ (var-get total-stx-staked) stake-amount))
    (update-user-stats tx-sender "create")
    
    (let ((current-staked (default-to u0 (map-get? user-total-staked tx-sender))))
      (map-set user-total-staked tx-sender (+ current-staked stake-amount))
    )
    
    (ok commitment-id)
  )
)

(define-public (log-progress (commitment-id uint))
  (let (
    (commitment (unwrap! (map-get? commitments commitment-id) err-not-found))
  )
    ;; Validations
    (asserts! (is-eq tx-sender (get creator commitment)) err-unauthorized)
    (asserts! (not (get completed commitment)) err-already-completed)
    (asserts! (not (get failed commitment)) err-already-failed)
    
    ;; Update progress count
    (map-set commitments commitment-id 
      (merge commitment { progress-updates: (+ (get progress-updates commitment) u1) })
    )
    
    (ok true)
  )
)

(define-public (complete-commitment (commitment-id uint))
  (let (
    (commitment (unwrap! (map-get? commitments commitment-id) err-not-found))
  )
    ;; Validations
    (asserts! (is-eq tx-sender (get creator commitment)) err-unauthorized)
    (asserts! (not (get completed commitment)) err-already-completed)
    (asserts! (not (get failed commitment)) err-already-failed)
    
    ;; Mark as completed
    (map-set commitments commitment-id (merge commitment { completed: true }))
    
    ;; Return stake to creator
    (try! (as-contract (stx-transfer? 
      (get stake-amount commitment) 
      tx-sender 
      (get creator commitment)
    )))
    
    ;; Update statistics
    (var-set total-commitments-completed (+ (var-get total-commitments-completed) u1))
    (update-user-stats tx-sender "complete")
    
    (ok true)
  )
)

(define-public (mark-failed (commitment-id uint))
  (let (
    (commitment (unwrap! (map-get? commitments commitment-id) err-not-found))
  )
    ;; Validations
    (asserts! (> stacks-block-height (get expires-at commitment)) err-not-expired)
    (asserts! (not (get completed commitment)) err-already-completed)
    (asserts! (not (get failed commitment)) err-already-failed)
    
    ;; Mark as failed
    (map-set commitments commitment-id (merge commitment { failed: true }))
    
    ;; Transfer stake to beneficiary
    (try! (as-contract (stx-transfer? 
      (get stake-amount commitment) 
      tx-sender 
      (get beneficiary commitment)
    )))
    
    ;; Update statistics
    (var-set total-commitments-failed (+ (var-get total-commitments-failed) u1))
    (update-user-stats (get creator commitment) "fail")
    
    (ok true)
  )
)

;; Read-Only Functions

(define-read-only (get-commitment (commitment-id uint))
  (map-get? commitments commitment-id)
)

(define-read-only (get-user-commitment-count (user principal))
  (default-to u0 (map-get? user-commitment-count user))
)

(define-read-only (get-user-completed-count (user principal))
  (default-to u0 (map-get? user-completed-count user))
)

(define-read-only (get-user-failed-count (user principal))
  (default-to u0 (map-get? user-failed-count user))
)

(define-read-only (get-user-total-staked (user principal))
  (default-to u0 (map-get? user-total-staked user))
)

(define-read-only (get-user-success-rate (user principal))
  (let (
    (completed (get-user-completed-count user))
    (failed (get-user-failed-count user))
    (total (+ completed failed))
  )
    (if (is-eq total u0)
      u0
      ;; Return percentage (multiplied by 100 for precision)
      (/ (* completed u10000) total)
    )
  )
)

(define-read-only (get-global-stats)
  {
    total-created: (var-get total-commitments-created),
    total-completed: (var-get total-commitments-completed),
    total-failed: (var-get total-commitments-failed),
    total-stx-staked: (var-get total-stx-staked)
  }
)

(define-read-only (is-commitment-active (commitment-id uint))
  (match (map-get? commitments commitment-id)
    commitment
      (and 
        (not (get completed commitment))
        (not (get failed commitment))
        (<= stacks-block-height (get expires-at commitment))
      )
    false
  )
)

(define-read-only (is-commitment-expired (commitment-id uint))
  (match (map-get? commitments commitment-id)
    commitment
      (and
        (> stacks-block-height (get expires-at commitment))
        (not (get completed commitment))
        (not (get failed commitment))
      )
    false
  )
)


;; title: social-contagion-amplifier
;; version: 1.0.0
;; summary: Broadcasts wins to increase peer participation
;; description: This contract amplifies commitment achievements across the network,
;;              tracks social influence metrics, and rewards consistent achievers
;;              to create positive behavioral contagion.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-not-found (err u201))
(define-constant err-unauthorized (err u202))
(define-constant err-already-broadcasted (err u203))
(define-constant err-invalid-commitment (err u204))
(define-constant err-no-wins (err u205))

(define-constant reputation-points-per-win u100)
(define-constant influence-boost-threshold u5)
(define-constant max-message-length u500)

;; Data Variables
(define-data-var broadcast-nonce uint u0)
(define-data-var total-broadcasts uint u0)
(define-data-var total-reputation-awarded uint u0)
(define-data-var most-influential-user (optional principal) none)

;; Data Maps
(define-map broadcasts
  uint
  {
    commitment-id: uint,
    broadcaster: principal,
    message: (string-ascii 500),
    broadcast-at: uint,
    engagement-score: uint,
    inspired-count: uint
  }
)

(define-map commitment-broadcasts uint uint) ;; commitment-id -> broadcast-id
(define-map user-reputation principal uint)
(define-map user-win-count principal uint)
(define-map user-broadcast-count principal uint)
(define-map user-influence-score principal uint)
(define-map inspired-by principal (list 50 principal)) ;; Track who inspired this user
(define-map inspires (tuple (user principal) (inspired principal)) bool) ;; Track influence relationships

;; Private Functions

(define-private (increment-broadcast-nonce)
  (let ((current-nonce (var-get broadcast-nonce)))
    (var-set broadcast-nonce (+ current-nonce u1))
    current-nonce
  )
)

(define-private (calculate-reputation-bonus (win-count uint))
  (if (>= win-count influence-boost-threshold)
    (* reputation-points-per-win u2) ;; Double points for consistent achievers
    reputation-points-per-win
  )
)

(define-private (update-most-influential)
  (let (
    (current-user tx-sender)
    (current-influence (default-to u0 (map-get? user-influence-score current-user)))
    (most-influential (var-get most-influential-user))
  )
    (match most-influential
      top-user
        (let ((top-influence (default-to u0 (map-get? user-influence-score top-user))))
          (if (> current-influence top-influence)
            (var-set most-influential-user (some current-user))
            true
          )
        )
      (var-set most-influential-user (some current-user))
    )
  )
)

;; Public Functions

(define-public (broadcast-win 
  (commitment-id uint)
  (message (string-ascii 500))
)
  (let (
    (broadcast-id (increment-broadcast-nonce))
    (existing-broadcast (map-get? commitment-broadcasts commitment-id))
  )
    ;; Validations
    (asserts! (is-none existing-broadcast) err-already-broadcasted)
    
    ;; Create broadcast record
    (map-set broadcasts broadcast-id {
      commitment-id: commitment-id,
      broadcaster: tx-sender,
      message: message,
      broadcast-at: stacks-block-height,
      engagement-score: u0,
      inspired-count: u0
    })
    
    ;; Link commitment to broadcast
    (map-set commitment-broadcasts commitment-id broadcast-id)
    
    ;; Update user stats
    (let (
      (current-wins (default-to u0 (map-get? user-win-count tx-sender)))
      (new-wins (+ current-wins u1))
      (current-broadcasts (default-to u0 (map-get? user-broadcast-count tx-sender)))
      (current-reputation (default-to u0 (map-get? user-reputation tx-sender)))
      (reputation-bonus (calculate-reputation-bonus new-wins))
      (new-reputation (+ current-reputation reputation-bonus))
    )
      (map-set user-win-count tx-sender new-wins)
      (map-set user-broadcast-count tx-sender (+ current-broadcasts u1))
      (map-set user-reputation tx-sender new-reputation)
      
      ;; Update global stats
      (var-set total-broadcasts (+ (var-get total-broadcasts) u1))
      (var-set total-reputation-awarded (+ (var-get total-reputation-awarded) reputation-bonus))
      
      ;; Check if user is most influential
      (update-most-influential)
    )
    
    (ok broadcast-id)
  )
)

(define-public (register-inspiration (broadcast-id uint) (inspired-by-user principal))
  (let (
    (broadcast (unwrap! (map-get? broadcasts broadcast-id) err-not-found))
    (influence-key {user: inspired-by-user, inspired: tx-sender})
  )
    ;; Prevent duplicate inspiration tracking
    (asserts! (is-none (map-get? inspires influence-key)) (ok false))
    
    ;; Record the inspiration relationship
    (map-set inspires influence-key true)
    
    ;; Update broadcast engagement
    (map-set broadcasts broadcast-id 
      (merge broadcast { 
        engagement-score: (+ (get engagement-score broadcast) u1),
        inspired-count: (+ (get inspired-count broadcast) u1)
      })
    )
    
    ;; Update inspired-by list for user
    (let ((current-list (default-to (list) (map-get? inspired-by tx-sender))))
      (if (< (len current-list) u50)
        (map-set inspired-by tx-sender (unwrap-panic (as-max-len? (append current-list inspired-by-user) u50)))
        true
      )
    )
    
    ;; Increase influence score of the inspiring user
    (let (
      (current-influence (default-to u0 (map-get? user-influence-score inspired-by-user)))
    )
      (map-set user-influence-score inspired-by-user (+ current-influence u10))
    )
    
    (ok true)
  )
)

(define-public (boost-engagement (broadcast-id uint))
  (let (
    (broadcast (unwrap! (map-get? broadcasts broadcast-id) err-not-found))
  )
    ;; Anyone can boost engagement
    (map-set broadcasts broadcast-id 
      (merge broadcast { engagement-score: (+ (get engagement-score broadcast) u1) })
    )
    
    ;; Small reputation bonus to broadcaster
    (let (
      (broadcaster (get broadcaster broadcast))
      (current-reputation (default-to u0 (map-get? user-reputation broadcaster)))
    )
      (map-set user-reputation broadcaster (+ current-reputation u5))
    )
    
    (ok true)
  )
)

(define-public (claim-influencer-badge)
  (let (
    (user-influence (default-to u0 (map-get? user-influence-score tx-sender)))
    (user-wins (default-to u0 (map-get? user-win-count tx-sender)))
  )
    ;; Must have significant influence and wins
    (asserts! (>= user-influence u50) err-no-wins)
    (asserts! (>= user-wins influence-boost-threshold) err-no-wins)
    
    ;; Award bonus reputation
    (let ((current-reputation (default-to u0 (map-get? user-reputation tx-sender))))
      (map-set user-reputation tx-sender (+ current-reputation u500))
    )
    
    (ok true)
  )
)

;; Read-Only Functions

(define-read-only (get-broadcast (broadcast-id uint))
  (map-get? broadcasts broadcast-id)
)

(define-read-only (get-broadcast-by-commitment (commitment-id uint))
  (match (map-get? commitment-broadcasts commitment-id)
    broadcast-id (map-get? broadcasts broadcast-id)
    none
  )
)

(define-read-only (get-user-reputation (user principal))
  (default-to u0 (map-get? user-reputation user))
)

(define-read-only (get-user-win-count (user principal))
  (default-to u0 (map-get? user-win-count user))
)

(define-read-only (get-user-broadcast-count (user principal))
  (default-to u0 (map-get? user-broadcast-count user))
)

(define-read-only (get-user-influence-score (user principal))
  (default-to u0 (map-get? user-influence-score user))
)

(define-read-only (get-inspired-by (user principal))
  (default-to (list) (map-get? inspired-by user))
)

(define-read-only (is-inspired-by (user principal) (influencer principal))
  (default-to false (map-get? inspires {user: influencer, inspired: user}))
)

(define-read-only (get-user-stats (user principal))
  {
    reputation: (get-user-reputation user),
    wins: (get-user-win-count user),
    broadcasts: (get-user-broadcast-count user),
    influence: (get-user-influence-score user)
  }
)

(define-read-only (get-global-stats)
  {
    total-broadcasts: (var-get total-broadcasts),
    total-reputation: (var-get total-reputation-awarded),
    most-influential: (var-get most-influential-user)
  }
)

(define-read-only (get-leaderboard-position (user principal))
  (let (
    (user-rep (get-user-reputation user))
  )
    ;; Simplified leaderboard - returns reputation score
    ;; In production, would implement proper ranking
    user-rep
  )
)

(define-read-only (is-influencer (user principal))
  (let (
    (influence (get-user-influence-score user))
    (wins (get-user-win-count user))
  )
    (and (>= influence u50) (>= wins influence-boost-threshold))
  )
)

(define-read-only (calculate-engagement-rate (broadcast-id uint))
  (match (map-get? broadcasts broadcast-id)
    broadcast
      (let ((engagement (get engagement-score broadcast)))
        ;; Return engagement score directly
        ;; In production, would calculate rate based on time and reach
        engagement
      )
    u0
  )
)


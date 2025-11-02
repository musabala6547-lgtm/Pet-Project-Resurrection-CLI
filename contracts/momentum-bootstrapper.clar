;; title: momentum-bootstrapper
;; version: 1.0.0
;; summary: Seeds streaks with low-friction wins
;; description: A smart contract for tracking development streaks and building momentum
;; through consistent, low-friction wins. Gamifies the resurrection process by rewarding
;; daily contributions and maintaining streak accountability.

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_STREAK_NOT_FOUND (err u201))
(define-constant ERR_WIN_NOT_FOUND (err u202))
(define-constant ERR_STREAK_ALREADY_EXISTS (err u203))
(define-constant ERR_INVALID_WIN_DATA (err u204))
(define-constant ERR_STREAK_BROKEN (err u205))
(define-constant BLOCKS_PER_DAY u144) ;; Approximately 144 blocks per day (10 min blocks)
(define-constant MAX_STREAK_GAP u288) ;; 2 days worth of blocks
(define-constant MILESTONE_BRONZE u7)
(define-constant MILESTONE_SILVER u30)
(define-constant MILESTONE_GOLD u100)
(define-constant MILESTONE_PLATINUM u365)

;; data vars
(define-data-var win-counter uint u0)
(define-data-var total-active-streaks uint u0)

;; data maps
(define-map streaks
  { user: principal }
  {
    current-streak: uint,
    longest-streak: uint,
    total-wins: uint,
    last-win-block: uint,
    started-at: uint,
    is-active: bool,
    milestone-reached: (string-ascii 20)
  }
)

(define-map wins
  { win-id: uint }
  {
    user: principal,
    title: (string-ascii 100),
    description: (string-utf8 300),
    recorded-at: uint,
    streak-number: uint
  }
)

(define-map user-wins-list
  { user: principal, index: uint }
  { win-id: uint }
)

(define-map daily-win-count
  { user: principal, day-block: uint }
  { count: uint }
)

(define-map leaderboard
  { rank: uint }
  { user: principal, streak-length: uint }
)

;; private functions
(define-private (calculate-day-block (block uint))
  (/ block BLOCKS_PER_DAY)
)

(define-private (is-streak-valid (last-block uint) (current-block uint))
  (let
    (
      (block-gap (- current-block last-block))
    )
    (<= block-gap MAX_STREAK_GAP)
  )
)

(define-private (get-milestone (streak-length uint))
  (if (>= streak-length MILESTONE_PLATINUM)
    "platinum"
    (if (>= streak-length MILESTONE_GOLD)
      "gold"
      (if (>= streak-length MILESTONE_SILVER)
        "silver"
        (if (>= streak-length MILESTONE_BRONZE)
          "bronze"
          "none"
        )
      )
    )
  )
)

(define-private (increment-streak (streak-data (tuple (current-streak uint) (longest-streak uint) (total-wins uint) (last-win-block uint) (started-at uint) (is-active bool) (milestone-reached (string-ascii 20)))))
  (let
    (
      (new-current (+ (get current-streak streak-data) u1))
      (new-longest (if (> (+ (get current-streak streak-data) u1) (get longest-streak streak-data))
        (+ (get current-streak streak-data) u1)
        (get longest-streak streak-data)
      ))
    )
    (merge streak-data {
      current-streak: new-current,
      longest-streak: new-longest,
      total-wins: (+ (get total-wins streak-data) u1),
      last-win-block: stacks-block-height,
      milestone-reached: (get-milestone new-current)
    })
  )
)

;; read only functions
(define-read-only (get-streak (user principal))
  (map-get? streaks { user: user })
)

(define-read-only (get-win (win-id uint))
  (map-get? wins { win-id: win-id })
)

(define-read-only (get-user-win-by-index (user principal) (index uint))
  (match (map-get? user-wins-list { user: user, index: index })
    win-ref (map-get? wins { win-id: (get win-id win-ref) })
    none
  )
)

(define-read-only (check-streak-status (user principal))
  (match (map-get? streaks { user: user })
    streak-data
      (let
        (
          (is-valid (is-streak-valid (get last-win-block streak-data) stacks-block-height))
        )
        (ok {
          user: user,
          current-streak: (get current-streak streak-data),
          longest-streak: (get longest-streak streak-data),
          total-wins: (get total-wins streak-data),
          is-active: (and (get is-active streak-data) is-valid),
          days-since-last-win: (/ (- stacks-block-height (get last-win-block streak-data)) BLOCKS_PER_DAY),
          milestone: (get milestone-reached streak-data)
        })
      )
    ERR_STREAK_NOT_FOUND
  )
)

(define-read-only (get-daily-stats (user principal))
  (let
    (
      (today (calculate-day-block stacks-block-height))
      (daily-count (default-to { count: u0 } (map-get? daily-win-count { user: user, day-block: today })))
    )
    (ok {
      wins-today: (get count daily-count),
      day-block: today
    })
  )
)

(define-read-only (get-win-counter)
  (ok (var-get win-counter))
)

(define-read-only (get-total-active-streaks)
  (ok (var-get total-active-streaks))
)

(define-read-only (get-milestone-progress (user principal))
  (match (map-get? streaks { user: user })
    streak-data
      (let
        (
          (current (get current-streak streak-data))
          (next-milestone (if (< current MILESTONE_BRONZE)
            MILESTONE_BRONZE
            (if (< current MILESTONE_SILVER)
              MILESTONE_SILVER
              (if (< current MILESTONE_GOLD)
                MILESTONE_GOLD
                MILESTONE_PLATINUM
              )
            )
          ))
        )
        (ok {
          current-streak: current,
          current-milestone: (get milestone-reached streak-data),
          next-milestone: next-milestone,
          progress-to-next: (if (<= current next-milestone)
            (/ (* current u100) next-milestone)
            u100
          )
        })
      )
    ERR_STREAK_NOT_FOUND
  )
)

;; public functions
(define-public (start-streak)
  (let
    (
      (existing-streak (map-get? streaks { user: tx-sender }))
    )
    (asserts! (is-none existing-streak) ERR_STREAK_ALREADY_EXISTS)
    
    (map-set streaks
      { user: tx-sender }
      {
        current-streak: u0,
        longest-streak: u0,
        total-wins: u0,
        last-win-block: stacks-block-height,
        started-at: stacks-block-height,
        is-active: true,
        milestone-reached: "none"
      }
    )
    
    (var-set total-active-streaks (+ (var-get total-active-streaks) u1))
    (ok true)
  )
)

(define-public (record-win (title (string-ascii 100)) (description (string-utf8 300)))
  (let
    (
      (streak-data (unwrap! (map-get? streaks { user: tx-sender }) ERR_STREAK_NOT_FOUND))
      (new-win-id (+ (var-get win-counter) u1))
      (today (calculate-day-block stacks-block-height))
      (daily-count (default-to { count: u0 } (map-get? daily-win-count { user: tx-sender, day-block: today })))
      (is-valid (is-streak-valid (get last-win-block streak-data) stacks-block-height))
    )
    (asserts! (get is-active streak-data) ERR_STREAK_BROKEN)
    (asserts! (> (len title) u0) ERR_INVALID_WIN_DATA)
    
    (let
      (
        (updated-streak (if is-valid
          (increment-streak streak-data)
          (merge streak-data {
            current-streak: u1,
            total-wins: (+ (get total-wins streak-data) u1),
            last-win-block: stacks-block-height,
            milestone-reached: "none"
          })
        ))
      )
      (map-set streaks
        { user: tx-sender }
        updated-streak
      )
      
      (map-set wins
        { win-id: new-win-id }
        {
          user: tx-sender,
          title: title,
          description: description,
          recorded-at: stacks-block-height,
          streak-number: (get current-streak updated-streak)
        }
      )
      
      (map-set user-wins-list
        { user: tx-sender, index: (get total-wins updated-streak) }
        { win-id: new-win-id }
      )
      
      (map-set daily-win-count
        { user: tx-sender, day-block: today }
        { count: (+ (get count daily-count) u1) }
      )
      
      (var-set win-counter new-win-id)
      (ok new-win-id)
    )
  )
)

(define-public (end-streak)
  (let
    (
      (streak-data (unwrap! (map-get? streaks { user: tx-sender }) ERR_STREAK_NOT_FOUND))
    )
    (asserts! (get is-active streak-data) ERR_UNAUTHORIZED)
    
    (map-set streaks
      { user: tx-sender }
      (merge streak-data { is-active: false })
    )
    
    (var-set total-active-streaks (- (var-get total-active-streaks) u1))
    (ok true)
  )
)

(define-public (resume-streak)
  (let
    (
      (streak-data (unwrap! (map-get? streaks { user: tx-sender }) ERR_STREAK_NOT_FOUND))
    )
    (asserts! (not (get is-active streak-data)) ERR_UNAUTHORIZED)
    
    (map-set streaks
      { user: tx-sender }
      (merge streak-data {
        is-active: true,
        current-streak: u0,
        last-win-block: stacks-block-height
      })
    )
    
    (var-set total-active-streaks (+ (var-get total-active-streaks) u1))
    (ok true)
  )
)

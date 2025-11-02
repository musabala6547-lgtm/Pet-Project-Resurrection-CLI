;; title: scope-trim-pass
;; version: 1.0.0
;; summary: Slices epics into 20-minute shippable pieces
;; description: A smart contract for decomposing large project epics into manageable,
;; time-boxed micro-tasks that can be completed in 20 minutes or less.
;; Tracks epic creation, task slicing, completion status, and progress metrics.

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_EPIC_NOT_FOUND (err u101))
(define-constant ERR_TASK_NOT_FOUND (err u102))
(define-constant ERR_INVALID_TIME_ESTIMATE (err u103))
(define-constant ERR_EPIC_ALREADY_COMPLETE (err u104))
(define-constant ERR_TASK_ALREADY_COMPLETE (err u105))
(define-constant ERR_INVALID_EPIC_ID (err u106))
(define-constant MAX_TIME_MINUTES u20)
(define-constant MIN_TIME_MINUTES u5)

;; data vars
(define-data-var epic-counter uint u0)
(define-data-var task-counter uint u0)

;; data maps
(define-map epics
  { epic-id: uint }
  {
    creator: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    total-estimated-minutes: uint,
    tasks-created: uint,
    tasks-completed: uint,
    created-at: uint,
    completed-at: (optional uint),
    is-active: bool
  }
)

(define-map tasks
  { task-id: uint }
  {
    epic-id: uint,
    creator: principal,
    title: (string-ascii 100),
    description: (string-utf8 300),
    estimated-minutes: uint,
    created-at: uint,
    completed-at: (optional uint),
    is-complete: bool
  }
)

(define-map user-epic-count
  { user: principal }
  { count: uint }
)

(define-map user-task-count
  { user: principal }
  { count: uint, completed: uint }
)

;; private functions
(define-private (is-valid-time-estimate (minutes uint))
  (and (>= minutes MIN_TIME_MINUTES) (<= minutes MAX_TIME_MINUTES))
)

;; read only functions
(define-read-only (get-epic (epic-id uint))
  (map-get? epics { epic-id: epic-id })
)

(define-read-only (get-task (task-id uint))
  (map-get? tasks { task-id: task-id })
)

(define-read-only (get-epic-progress (epic-id uint))
  (match (map-get? epics { epic-id: epic-id })
    epic-data
      (ok {
        epic-id: epic-id,
        tasks-total: (get tasks-created epic-data),
        tasks-completed: (get tasks-completed epic-data),
        completion-percentage: (if (> (get tasks-created epic-data) u0)
          (/ (* (get tasks-completed epic-data) u100) (get tasks-created epic-data))
          u0
        ),
        is-active: (get is-active epic-data)
      })
    ERR_EPIC_NOT_FOUND
  )
)

(define-read-only (get-user-stats (user principal))
  (let
    (
      (epic-stats (default-to { count: u0 } (map-get? user-epic-count { user: user })))
      (task-stats (default-to { count: u0, completed: u0 } (map-get? user-task-count { user: user })))
    )
    (ok {
      total-epics: (get count epic-stats),
      total-tasks: (get count task-stats),
      completed-tasks: (get completed task-stats),
      completion-rate: (if (> (get count task-stats) u0)
        (/ (* (get completed task-stats) u100) (get count task-stats))
        u0
      )
    })
  )
)

(define-read-only (get-epic-counter)
  (ok (var-get epic-counter))
)

(define-read-only (get-task-counter)
  (ok (var-get task-counter))
)

;; public functions
(define-public (create-epic (title (string-ascii 100)) (description (string-utf8 500)) (total-estimated-minutes uint))
  (let
    (
      (new-epic-id (+ (var-get epic-counter) u1))
      (user-epics (default-to { count: u0 } (map-get? user-epic-count { user: tx-sender })))
    )
    (asserts! (> total-estimated-minutes u0) ERR_INVALID_TIME_ESTIMATE)
    
    (map-set epics
      { epic-id: new-epic-id }
      {
        creator: tx-sender,
        title: title,
        description: description,
        total-estimated-minutes: total-estimated-minutes,
        tasks-created: u0,
        tasks-completed: u0,
        created-at: stacks-block-height,
        completed-at: none,
        is-active: true
      }
    )
    
    (map-set user-epic-count
      { user: tx-sender }
      { count: (+ (get count user-epics) u1) }
    )
    
    (var-set epic-counter new-epic-id)
    (ok new-epic-id)
  )
)

(define-public (slice-epic (epic-id uint) (title (string-ascii 100)) (description (string-utf8 300)) (estimated-minutes uint))
  (let
    (
      (epic-data (unwrap! (map-get? epics { epic-id: epic-id }) ERR_EPIC_NOT_FOUND))
      (new-task-id (+ (var-get task-counter) u1))
      (user-tasks (default-to { count: u0, completed: u0 } (map-get? user-task-count { user: tx-sender })))
    )
    (asserts! (is-eq (get creator epic-data) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (get is-active epic-data) ERR_EPIC_ALREADY_COMPLETE)
    (asserts! (is-valid-time-estimate estimated-minutes) ERR_INVALID_TIME_ESTIMATE)
    
    (map-set tasks
      { task-id: new-task-id }
      {
        epic-id: epic-id,
        creator: tx-sender,
        title: title,
        description: description,
        estimated-minutes: estimated-minutes,
        created-at: stacks-block-height,
        completed-at: none,
        is-complete: false
      }
    )
    
    (map-set epics
      { epic-id: epic-id }
      (merge epic-data { tasks-created: (+ (get tasks-created epic-data) u1) })
    )
    
    (map-set user-task-count
      { user: tx-sender }
      { count: (+ (get count user-tasks) u1), completed: (get completed user-tasks) }
    )
    
    (var-set task-counter new-task-id)
    (ok new-task-id)
  )
)

(define-public (complete-task (task-id uint))
  (let
    (
      (task-data (unwrap! (map-get? tasks { task-id: task-id }) ERR_TASK_NOT_FOUND))
      (epic-data (unwrap! (map-get? epics { epic-id: (get epic-id task-data) }) ERR_EPIC_NOT_FOUND))
      (user-tasks (default-to { count: u0, completed: u0 } (map-get? user-task-count { user: tx-sender })))
    )
    (asserts! (is-eq (get creator task-data) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (get is-complete task-data)) ERR_TASK_ALREADY_COMPLETE)
    
    (map-set tasks
      { task-id: task-id }
      (merge task-data {
        is-complete: true,
        completed-at: (some stacks-block-height)
      })
    )
    
    (let
      (
        (new-completed-count (+ (get tasks-completed epic-data) u1))
      )
      (map-set epics
        { epic-id: (get epic-id task-data) }
        (merge epic-data {
          tasks-completed: new-completed-count,
          is-active: (< new-completed-count (get tasks-created epic-data)),
          completed-at: (if (is-eq new-completed-count (get tasks-created epic-data))
            (some stacks-block-height)
            (get completed-at epic-data)
          )
        })
      )
    )
    
    (map-set user-task-count
      { user: tx-sender }
      { count: (get count user-tasks), completed: (+ (get completed user-tasks) u1) }
    )
    
    (ok true)
  )
)

(define-public (reopen-epic (epic-id uint))
  (let
    (
      (epic-data (unwrap! (map-get? epics { epic-id: epic-id }) ERR_EPIC_NOT_FOUND))
    )
    (asserts! (is-eq (get creator epic-data) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (get is-active epic-data)) ERR_INVALID_EPIC_ID)
    
    (map-set epics
      { epic-id: epic-id }
      (merge epic-data { is-active: true, completed-at: none })
    )
    
    (ok true)
  )
)

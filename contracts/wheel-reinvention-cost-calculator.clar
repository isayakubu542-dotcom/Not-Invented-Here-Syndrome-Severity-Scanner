;; title: wheel-reinvention-cost-calculator
;; version: 1.0.0
;; summary: Tracks the real cost of reinventing wheels - npm install (2 seconds) vs custom implementation (40+ hours)
;; description: This contract quantifies development time wasted on custom implementations when standard libraries exist.
;;              Compares instant dependency installation against weeks of debugging edge cases.

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_PROJECT_NOT_FOUND (err u101))
(define-constant ERR_PROJECT_EXISTS (err u102))
(define-constant ERR_INVALID_HOURS (err u103))
(define-constant ERR_INVALID_CHOICE (err u104))
(define-constant ERR_PROJECT_COMPLETED (err u105))
(define-constant LIBRARY_INSTALL_TIME_SECONDS u2)
(define-constant SECONDS_PER_HOUR u3600)

;; data vars
(define-data-var project-counter uint u0)
(define-data-var total-hours-wasted uint u0)

;; data maps
(define-map projects
  { project-id: uint }
  {
    owner: principal,
    project-name: (string-ascii 100),
    implementation-choice: (string-ascii 20),
    library-name: (string-ascii 100),
    start-block: uint,
    initial-implementation-hours: uint,
    debugging-hours: uint,
    maintenance-hours: uint,
    total-custom-hours: uint,
    library-equivalent-hours: uint,
    completed: bool,
    edge-cases-found: uint,
    times-almost-gave-up: uint
  }
)

(define-map user-projects
  { owner: principal }
  { project-ids: (list 100 uint) }
)

(define-map global-stats
  { stat-type: (string-ascii 50) }
  { value: uint }
)

;; private functions
(define-private (calculate-library-time-in-hours)
  ;; Library installation takes ~2 seconds, convert to hours for comparison
  (/ LIBRARY_INSTALL_TIME_SECONDS SECONDS_PER_HOUR)
)

(define-private (calculate-time-wasted (custom-hours uint))
  ;; Calculate actual wasted time: custom implementation hours minus library install time
  (if (> custom-hours (calculate-library-time-in-hours))
    (- custom-hours (calculate-library-time-in-hours))
    u0
  )
)

(define-private (update-user-project-list (user principal) (project-id uint))
  (let (
    (current-projects (default-to { project-ids: (list) } (map-get? user-projects { owner: user })))
    (project-list (get project-ids current-projects))
  )
    (map-set user-projects
      { owner: user }
      { project-ids: (unwrap-panic (as-max-len? (append project-list project-id) u100)) }
    )
  )
)

(define-private (increment-global-stat (stat-name (string-ascii 50)) (increment uint))
  (let (
    (current-stat (default-to { value: u0 } (map-get? global-stats { stat-type: stat-name })))
    (current-value (get value current-stat))
  )
    (map-set global-stats
      { stat-type: stat-name }
      { value: (+ current-value increment) }
    )
  )
)

;; public functions
(define-public (start-project 
  (project-name (string-ascii 100))
  (library-name (string-ascii 100))
  (implementation-choice (string-ascii 20))
)
  (let (
    (new-project-id (+ (var-get project-counter) u1))
  )
    ;; Validate implementation choice
    (asserts! (or (is-eq implementation-choice "custom") (is-eq implementation-choice "library")) ERR_INVALID_CHOICE)
    
    ;; Create new project
    (map-set projects
      { project-id: new-project-id }
      {
        owner: tx-sender,
        project-name: project-name,
        implementation-choice: implementation-choice,
        library-name: library-name,
        start-block: stacks-block-height,
        initial-implementation-hours: u0,
        debugging-hours: u0,
        maintenance-hours: u0,
        total-custom-hours: u0,
        library-equivalent-hours: (calculate-library-time-in-hours),
        completed: false,
        edge-cases-found: u0,
        times-almost-gave-up: u0
      }
    )
    
    ;; Update user project list
    (update-user-project-list tx-sender new-project-id)
    
    ;; Increment counter
    (var-set project-counter new-project-id)
    
    ;; Update global stats
    (increment-global-stat "total-projects" u1)
    (if (is-eq implementation-choice "custom")
      (increment-global-stat "custom-implementations" u1)
      (increment-global-stat "library-uses" u1)
    )
    
    (ok new-project-id)
  )
)

(define-public (log-implementation-hours (project-id uint) (hours uint))
  (let (
    (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
  )
    (asserts! (is-eq (get owner project) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (get completed project)) ERR_PROJECT_COMPLETED)
    (asserts! (> hours u0) ERR_INVALID_HOURS)
    
    (map-set projects
      { project-id: project-id }
      (merge project { 
        initial-implementation-hours: (+ (get initial-implementation-hours project) hours),
        total-custom-hours: (+ (get total-custom-hours project) hours)
      })
    )
    (ok true)
  )
)

(define-public (log-debugging-hours (project-id uint) (hours uint))
  (let (
    (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
  )
    (asserts! (is-eq (get owner project) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (get completed project)) ERR_PROJECT_COMPLETED)
    (asserts! (> hours u0) ERR_INVALID_HOURS)
    
    (map-set projects
      { project-id: project-id }
      (merge project { 
        debugging-hours: (+ (get debugging-hours project) hours),
        total-custom-hours: (+ (get total-custom-hours project) hours)
      })
    )
    (ok true)
  )
)

(define-public (log-maintenance-hours (project-id uint) (hours uint))
  (let (
    (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
  )
    (asserts! (is-eq (get owner project) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (get completed project)) ERR_PROJECT_COMPLETED)
    (asserts! (> hours u0) ERR_INVALID_HOURS)
    
    (map-set projects
      { project-id: project-id }
      (merge project { 
        maintenance-hours: (+ (get maintenance-hours project) hours),
        total-custom-hours: (+ (get total-custom-hours project) hours)
      })
    )
    (ok true)
  )
)

(define-public (log-edge-case-discovery (project-id uint))
  (let (
    (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
  )
    (asserts! (is-eq (get owner project) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (get completed project)) ERR_PROJECT_COMPLETED)
    
    (map-set projects
      { project-id: project-id }
      (merge project { edge-cases-found: (+ (get edge-cases-found project) u1) })
    )
    (ok true)
  )
)

(define-public (log-almost-gave-up (project-id uint))
  (let (
    (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
  )
    (asserts! (is-eq (get owner project) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (get completed project)) ERR_PROJECT_COMPLETED)
    
    (map-set projects
      { project-id: project-id }
      (merge project { times-almost-gave-up: (+ (get times-almost-gave-up project) u1) })
    )
    (ok true)
  )
)

(define-public (complete-project (project-id uint))
  (let (
    (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
    (total-hours (get total-custom-hours project))
    (time-wasted (calculate-time-wasted total-hours))
  )
    (asserts! (is-eq (get owner project) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (get completed project)) ERR_PROJECT_COMPLETED)
    
    (map-set projects
      { project-id: project-id }
      (merge project { completed: true })
    )
    
    ;; Update global wasted hours if custom implementation
    (if (is-eq (get implementation-choice project) "custom")
      (var-set total-hours-wasted (+ (var-get total-hours-wasted) time-wasted))
      true
    )
    
    (ok { 
      total-hours: total-hours,
      library-hours: (get library-equivalent-hours project),
      time-wasted: time-wasted,
      edge-cases-found: (get edge-cases-found project)
    })
  )
)

;; read only functions
(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

(define-read-only (get-user-projects (user principal))
  (map-get? user-projects { owner: user })
)

(define-read-only (get-project-cost-comparison (project-id uint))
  (let (
    (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
    (custom-hours (get total-custom-hours project))
    (library-hours (get library-equivalent-hours project))
  )
    (ok {
      project-name: (get project-name project),
      implementation-choice: (get implementation-choice project),
      custom-hours: custom-hours,
      library-hours: library-hours,
      time-wasted: (calculate-time-wasted custom-hours),
      efficiency-ratio: (if (> library-hours u0) (/ (* custom-hours u100) library-hours) u0),
      edge-cases-found: (get edge-cases-found project),
      times-almost-gave-up: (get times-almost-gave-up project)
    })
  )
)

(define-read-only (get-total-hours-wasted)
  (ok (var-get total-hours-wasted))
)

(define-read-only (get-project-counter)
  (ok (var-get project-counter))
)

(define-read-only (get-global-stat (stat-name (string-ascii 50)))
  (map-get? global-stats { stat-type: stat-name })
)


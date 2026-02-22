;; title: edge-case-discovery-pain-metric
;; version: 1.0.0
;; summary: Tracks the painful journey of discovering why that mature library is actually 50KB for good reasons
;; description: Measures edge case discoveries, bug severity, and the timeline from "dependencies bloat my app" 
;;              to "okay fine, installing lodash". Chronicles the slow realization that libraries exist for a reason.

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_IMPLEMENTATION_NOT_FOUND (err u201))
(define-constant ERR_EDGE_CASE_NOT_FOUND (err u202))
(define-constant ERR_INVALID_SEVERITY (err u203))
(define-constant ERR_ALREADY_ADMITTED (err u204))
(define-constant ERR_INVALID_PAIN_LEVEL (err u205))

;; Severity levels: 1=minor, 2=moderate, 3=major, 4=critical, 5=catastrophic
(define-constant SEVERITY_MINOR u1)
(define-constant SEVERITY_MODERATE u2)
(define-constant SEVERITY_MAJOR u3)
(define-constant SEVERITY_CRITICAL u4)
(define-constant SEVERITY_CATASTROPHIC u5)

;; data vars
(define-data-var implementation-counter uint u0)
(define-data-var edge-case-counter uint u0)
(define-data-var total-pain-score uint u0)
(define-data-var total-admissions uint u0)

;; data maps
(define-map custom-implementations
  { implementation-id: uint }
  {
    owner: principal,
    implementation-name: (string-ascii 100),
    rejected-library: (string-ascii 100),
    start-block: uint,
    edge-cases-discovered: uint,
    total-pain-score: uint,
    bugs-in-production: uint,
    hours-spent-fixing: uint,
    library-size-kb: uint,
    custom-size-kb: uint,
    admitted-need-library: bool,
    admission-block: uint,
    blocks-until-admission: uint
  }
)

(define-map edge-cases
  { edge-case-id: uint }
  {
    implementation-id: uint,
    discoverer: principal,
    case-description: (string-ascii 200),
    severity: uint,
    discovered-block: uint,
    pain-level: uint,
    hours-to-fix: uint,
    would-library-handle: bool,
    fixed: bool
  }
)

(define-map implementation-edge-cases
  { implementation-id: uint }
  { edge-case-ids: (list 100 uint) }
)

(define-map user-implementations
  { owner: principal }
  { implementation-ids: (list 50 uint) }
)

(define-map pain-statistics
  { stat-type: (string-ascii 50) }
  { 
    count: uint,
    total-pain: uint,
    average-pain: uint
  }
)

;; private functions
(define-private (calculate-pain-score (severity uint) (pain-level uint))
  ;; Pain score = severity * pain-level, max 25 (5*5)
  (* severity pain-level)
)

(define-private (add-edge-case-to-implementation (impl-id uint) (edge-case-id uint))
  (let (
    (current-cases (default-to { edge-case-ids: (list) } 
                                (map-get? implementation-edge-cases { implementation-id: impl-id })))
    (case-list (get edge-case-ids current-cases))
  )
    (map-set implementation-edge-cases
      { implementation-id: impl-id }
      { edge-case-ids: (unwrap-panic (as-max-len? (append case-list edge-case-id) u100)) }
    )
  )
)

(define-private (add-implementation-to-user (user principal) (impl-id uint))
  (let (
    (current-impls (default-to { implementation-ids: (list) } 
                               (map-get? user-implementations { owner: user })))
    (impl-list (get implementation-ids current-impls))
  )
    (map-set user-implementations
      { owner: user }
      { implementation-ids: (unwrap-panic (as-max-len? (append impl-list impl-id) u50)) }
    )
  )
)

(define-private (update-pain-statistics (severity uint) (pain-score uint))
  (let (
    (stat-key (if (is-eq severity SEVERITY_MINOR) "minor-cases"
              (if (is-eq severity SEVERITY_MODERATE) "moderate-cases"
              (if (is-eq severity SEVERITY_MAJOR) "major-cases"
              (if (is-eq severity SEVERITY_CRITICAL) "critical-cases" "catastrophic-cases")))))
    (current-stat (default-to { count: u0, total-pain: u0, average-pain: u0 } 
                              (map-get? pain-statistics { stat-type: stat-key })))
    (new-count (+ (get count current-stat) u1))
    (new-total (+ (get total-pain current-stat) pain-score))
  )
    (map-set pain-statistics
      { stat-type: stat-key }
      { 
        count: new-count,
        total-pain: new-total,
        average-pain: (/ new-total new-count)
      }
    )
  )
)

;; public functions
(define-public (register-custom-implementation
  (implementation-name (string-ascii 100))
  (rejected-library (string-ascii 100))
  (library-size-kb uint)
  (custom-size-kb uint)
)
  (let (
    (new-impl-id (+ (var-get implementation-counter) u1))
  )
    (map-set custom-implementations
      { implementation-id: new-impl-id }
      {
        owner: tx-sender,
        implementation-name: implementation-name,
        rejected-library: rejected-library,
        start-block: stacks-block-height,
        edge-cases-discovered: u0,
        total-pain-score: u0,
        bugs-in-production: u0,
        hours-spent-fixing: u0,
        library-size-kb: library-size-kb,
        custom-size-kb: custom-size-kb,
        admitted-need-library: false,
        admission-block: u0,
        blocks-until-admission: u0
      }
    )
    
    (add-implementation-to-user tx-sender new-impl-id)
    (var-set implementation-counter new-impl-id)
    
    (ok new-impl-id)
  )
)

(define-public (report-edge-case
  (implementation-id uint)
  (case-description (string-ascii 200))
  (severity uint)
  (pain-level uint)
  (hours-to-fix uint)
  (would-library-handle bool)
)
  (let (
    (implementation (unwrap! (map-get? custom-implementations { implementation-id: implementation-id }) 
                             ERR_IMPLEMENTATION_NOT_FOUND))
    (new-edge-case-id (+ (var-get edge-case-counter) u1))
    (pain-score (calculate-pain-score severity pain-level))
  )
    ;; Validate inputs
    (asserts! (and (>= severity SEVERITY_MINOR) (<= severity SEVERITY_CATASTROPHIC)) ERR_INVALID_SEVERITY)
    (asserts! (and (>= pain-level u1) (<= pain-level u5)) ERR_INVALID_PAIN_LEVEL)
    
    ;; Create edge case record
    (map-set edge-cases
      { edge-case-id: new-edge-case-id }
      {
        implementation-id: implementation-id,
        discoverer: tx-sender,
        case-description: case-description,
        severity: severity,
        discovered-block: stacks-block-height,
        pain-level: pain-level,
        hours-to-fix: hours-to-fix,
        would-library-handle: would-library-handle,
        fixed: false
      }
    )
    
    ;; Update implementation stats
    (map-set custom-implementations
      { implementation-id: implementation-id }
      (merge implementation {
        edge-cases-discovered: (+ (get edge-cases-discovered implementation) u1),
        total-pain-score: (+ (get total-pain-score implementation) pain-score),
        hours-spent-fixing: (+ (get hours-spent-fixing implementation) hours-to-fix),
        bugs-in-production: (if would-library-handle 
                               (+ (get bugs-in-production implementation) u1)
                               (get bugs-in-production implementation))
      })
    )
    
    ;; Update global counters
    (var-set edge-case-counter new-edge-case-id)
    (var-set total-pain-score (+ (var-get total-pain-score) pain-score))
    
    ;; Update statistics
    (update-pain-statistics severity pain-score)
    (add-edge-case-to-implementation implementation-id new-edge-case-id)
    
    (ok new-edge-case-id)
  )
)

(define-public (mark-edge-case-fixed (edge-case-id uint))
  (let (
    (edge-case (unwrap! (map-get? edge-cases { edge-case-id: edge-case-id }) ERR_EDGE_CASE_NOT_FOUND))
    (implementation (unwrap! (map-get? custom-implementations 
                                      { implementation-id: (get implementation-id edge-case) })
                             ERR_IMPLEMENTATION_NOT_FOUND))
  )
    (asserts! (or (is-eq (get discoverer edge-case) tx-sender)
                  (is-eq (get owner implementation) tx-sender)) ERR_UNAUTHORIZED)
    
    (map-set edge-cases
      { edge-case-id: edge-case-id }
      (merge edge-case { fixed: true })
    )
    (ok true)
  )
)

(define-public (admit-need-for-library (implementation-id uint))
  (let (
    (implementation (unwrap! (map-get? custom-implementations { implementation-id: implementation-id }) 
                             ERR_IMPLEMENTATION_NOT_FOUND))
    (blocks-elapsed (- stacks-block-height (get start-block implementation)))
  )
    (asserts! (is-eq (get owner implementation) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (get admitted-need-library implementation)) ERR_ALREADY_ADMITTED)
    
    (map-set custom-implementations
      { implementation-id: implementation-id }
      (merge implementation {
        admitted-need-library: true,
        admission-block: stacks-block-height,
        blocks-until-admission: blocks-elapsed
      })
    )
    
    (var-set total-admissions (+ (var-get total-admissions) u1))
    
    (ok {
      blocks-until-admission: blocks-elapsed,
      edge-cases-discovered: (get edge-cases-discovered implementation),
      total-pain-score: (get total-pain-score implementation),
      message: "Okay fine, installing the library"
    })
  )
)

(define-public (update-implementation-sizes (implementation-id uint) (new-custom-size uint))
  (let (
    (implementation (unwrap! (map-get? custom-implementations { implementation-id: implementation-id }) 
                             ERR_IMPLEMENTATION_NOT_FOUND))
  )
    (asserts! (is-eq (get owner implementation) tx-sender) ERR_UNAUTHORIZED)
    
    (map-set custom-implementations
      { implementation-id: implementation-id }
      (merge implementation { custom-size-kb: new-custom-size })
    )
    (ok true)
  )
)

;; read only functions
(define-read-only (get-implementation (implementation-id uint))
  (map-get? custom-implementations { implementation-id: implementation-id })
)

(define-read-only (get-edge-case (edge-case-id uint))
  (map-get? edge-cases { edge-case-id: edge-case-id })
)

(define-read-only (get-implementation-edge-cases (implementation-id uint))
  (map-get? implementation-edge-cases { implementation-id: implementation-id })
)

(define-read-only (get-user-implementations (user principal))
  (map-get? user-implementations { owner: user })
)

(define-read-only (get-pain-analysis (implementation-id uint))
  (let (
    (implementation (unwrap! (map-get? custom-implementations { implementation-id: implementation-id }) 
                             ERR_IMPLEMENTATION_NOT_FOUND))
  )
    (ok {
      implementation-name: (get implementation-name implementation),
      rejected-library: (get rejected-library implementation),
      edge-cases-discovered: (get edge-cases-discovered implementation),
      total-pain-score: (get total-pain-score implementation),
      bugs-in-production: (get bugs-in-production implementation),
      hours-spent-fixing: (get hours-spent-fixing implementation),
      library-size-kb: (get library-size-kb implementation),
      custom-size-kb: (get custom-size-kb implementation),
      size-bloat: (if (> (get custom-size-kb implementation) (get library-size-kb implementation))
                     (- (get custom-size-kb implementation) (get library-size-kb implementation))
                     u0),
      admitted-need-library: (get admitted-need-library implementation),
      blocks-until-admission: (get blocks-until-admission implementation)
    })
  )
)

(define-read-only (get-global-pain-stats)
  (ok {
    total-implementations: (var-get implementation-counter),
    total-edge-cases: (var-get edge-case-counter),
    total-pain-score: (var-get total-pain-score),
    total-admissions: (var-get total-admissions),
    average-pain-per-implementation: (if (> (var-get implementation-counter) u0)
                                       (/ (var-get total-pain-score) (var-get implementation-counter))
                                       u0)
  })
)

(define-read-only (get-pain-statistics-by-severity (severity-name (string-ascii 50)))
  (map-get? pain-statistics { stat-type: severity-name })
)

(define-read-only (calculate-admission-likelihood (implementation-id uint))
  (let (
    (implementation (unwrap! (map-get? custom-implementations { implementation-id: implementation-id }) 
                             ERR_IMPLEMENTATION_NOT_FOUND))
    (edge-case-count (get edge-cases-discovered implementation))
    (pain-score (get total-pain-score implementation))
    (bugs (get bugs-in-production implementation))
  )
    ;; Simple heuristic: high edge cases + high pain + bugs = likely to admit
    (ok {
      edge-case-factor: edge-case-count,
      pain-factor: pain-score,
      bug-factor: bugs,
      likelihood-score: (+ (+ (* edge-case-count u10) (* pain-score u2)) (* bugs u15)),
      recommendation: (if (> (+ (+ (* edge-case-count u10) (* pain-score u2)) (* bugs u15)) u100)
                         "Strongly consider using the library"
                         "Monitor the situation")
    })
  )
)


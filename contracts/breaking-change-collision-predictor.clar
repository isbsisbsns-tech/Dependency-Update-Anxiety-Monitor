;; Breaking Change Collision Predictor
;; A smart contract to estimate the probability of breaking changes when updating dependencies
;; and track the anxiety levels associated with package updates

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-package (err u101))
(define-constant err-invalid-version (err u102))
(define-constant err-not-found (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-risk-level (err u105))
(define-constant err-invalid-depth (err u106))

;; Risk level constants (percentages 0-100)
(define-constant max-risk-score u100)
(define-constant high-risk-threshold u75)
(define-constant medium-risk-threshold u50)
(define-constant low-risk-threshold u25)

;; Data Variables
(define-data-var total-predictions uint u0)
(define-data-var total-updates-attempted uint u0)
(define-data-var total-updates-failed uint u0)
(define-data-var global-anxiety-level uint u0)

;; Data Maps

;; Store package update history
(define-map update-history
  { package-name: (string-ascii 64), from-version: (string-ascii 32) }
  {
    to-version: (string-ascii 32),
    risk-score: uint,
    success: bool,
    timestamp: uint,
    anxiety-level: uint
  }
)

;; Store risk predictions
(define-map risk-predictions
  { prediction-id: uint }
  {
    package-name: (string-ascii 64),
    from-version: (string-ascii 32),
    to-version: (string-ascii 32),
    estimated-risk: uint,
    dependency-depth: uint,
    created-by: principal,
    timestamp: uint
  }
)

;; Store package metadata
(define-map package-metadata
  { package-name: (string-ascii 64) }
  {
    total-updates: uint,
    failed-updates: uint,
    average-risk: uint,
    last-update-timestamp: uint
  }
)

;; Store user anxiety profiles
(define-map user-anxiety-profiles
  { user: principal }
  {
    total-predictions: uint,
    high-risk-predictions: uint,
    anxiety-score: uint,
    last-interaction: uint
  }
)

;; Private Functions

;; Calculate base risk score based on version jump magnitude
(define-private (calculate-base-risk (from-major uint) (to-major uint) (from-minor uint) (to-minor uint))
  (let
    (
      (major-jump (if (> to-major from-major) (- to-major from-major) u0))
      (minor-jump (if (> to-minor from-minor) (- to-minor from-minor) u0))
      (major-risk (* major-jump u30))
      (minor-risk (* minor-jump u10))
    )
    (if (> (+ major-risk minor-risk) max-risk-score)
      max-risk-score
      (+ major-risk minor-risk)
    )
  )
)

;; Calculate risk multiplier based on dependency depth
(define-private (calculate-depth-multiplier (depth uint))
  (if (<= depth u5)
    u100
    (if (<= depth u10)
      u125
      (if (<= depth u20)
        u150
        u175
      )
    )
  )
)

;; Apply depth multiplier to risk score
(define-private (apply-depth-multiplier (base-risk uint) (multiplier uint))
  (let
    (
      (adjusted-risk (/ (* base-risk multiplier) u100))
    )
    (if (> adjusted-risk max-risk-score)
      max-risk-score
      adjusted-risk
    )
  )
)

;; Update global anxiety level
(define-private (update-global-anxiety (new-risk uint))
  (let
    (
      (current-anxiety (var-get global-anxiety-level))
      (total-preds (var-get total-predictions))
      (new-total (+ total-preds u1))
      (weighted-anxiety (/ (+ (* current-anxiety total-preds) new-risk) new-total))
    )
    (var-set global-anxiety-level weighted-anxiety)
  )
)

;; Public Functions

;; Estimate collision risk for a package update
(define-public (estimate-collision-risk 
    (package-name (string-ascii 64))
    (from-version (string-ascii 32))
    (to-version (string-ascii 32))
    (dependency-depth uint)
  )
  (let
    (
      (prediction-id (+ (var-get total-predictions) u1))
      ;; Simplified version parsing - using dependency depth as proxy for version difference
      (base-risk (if (<= dependency-depth u10) u30 u60))
      (depth-multiplier (calculate-depth-multiplier dependency-depth))
      (final-risk (apply-depth-multiplier base-risk depth-multiplier))
      (current-user tx-sender)
    )
    ;; Validate inputs
    (asserts! (> (len package-name) u0) err-invalid-package)
    (asserts! (> (len from-version) u0) err-invalid-version)
    (asserts! (> (len to-version) u0) err-invalid-version)
    (asserts! (<= dependency-depth u100) err-invalid-depth)
    
    ;; Store prediction
    (map-set risk-predictions
      { prediction-id: prediction-id }
      {
        package-name: package-name,
        from-version: from-version,
        to-version: to-version,
        estimated-risk: final-risk,
        dependency-depth: dependency-depth,
        created-by: current-user,
        timestamp: stacks-block-height
      }
    )
    
    ;; Update counters
    (var-set total-predictions prediction-id)
    (update-global-anxiety final-risk)
    
    ;; Update user anxiety profile
    (match (map-get? user-anxiety-profiles { user: current-user })
      existing-profile
        (map-set user-anxiety-profiles
          { user: current-user }
          {
            total-predictions: (+ (get total-predictions existing-profile) u1),
            high-risk-predictions: (if (>= final-risk high-risk-threshold)
              (+ (get high-risk-predictions existing-profile) u1)
              (get high-risk-predictions existing-profile)
            ),
            anxiety-score: (/ (+ (get anxiety-score existing-profile) final-risk) u2),
            last-interaction: stacks-block-height
          }
        )
      (map-set user-anxiety-profiles
        { user: current-user }
        {
          total-predictions: u1,
          high-risk-predictions: (if (>= final-risk high-risk-threshold) u1 u0),
          anxiety-score: final-risk,
          last-interaction: stacks-block-height
        }
      )
    )
    
    (ok {
      prediction-id: prediction-id,
      estimated-risk: final-risk,
      risk-level: (if (>= final-risk high-risk-threshold)
        "EXTREME_PANIC"
        (if (>= final-risk medium-risk-threshold)
          "MODERATE_CONCERN"
          "CAUTIOUS_OPTIMISM"
        )
      )
    })
  )
)

;; Record an actual update attempt and its outcome
(define-public (record-update-attempt
    (package-name (string-ascii 64))
    (from-version (string-ascii 32))
    (to-version (string-ascii 32))
    (success bool)
    (risk-score uint)
  )
  (begin
    ;; Validate inputs
    (asserts! (> (len package-name) u0) err-invalid-package)
    (asserts! (> (len from-version) u0) err-invalid-version)
    (asserts! (> (len to-version) u0) err-invalid-version)
    (asserts! (<= risk-score max-risk-score) err-invalid-risk-level)
    
    ;; Store update history
    (map-set update-history
      { package-name: package-name, from-version: from-version }
      {
        to-version: to-version,
        risk-score: risk-score,
        success: success,
        timestamp: stacks-block-height,
        anxiety-level: (if success u20 u95)
      }
    )
    
    ;; Update global counters
    (var-set total-updates-attempted (+ (var-get total-updates-attempted) u1))
    (if (not success)
      (var-set total-updates-failed (+ (var-get total-updates-failed) u1))
      true
    )
    
    ;; Update package metadata
    (match (map-get? package-metadata { package-name: package-name })
      existing-meta
        (map-set package-metadata
          { package-name: package-name }
          {
            total-updates: (+ (get total-updates existing-meta) u1),
            failed-updates: (if success 
              (get failed-updates existing-meta)
              (+ (get failed-updates existing-meta) u1)
            ),
            average-risk: (/ (+ (get average-risk existing-meta) risk-score) u2),
            last-update-timestamp: stacks-block-height
          }
        )
      (map-set package-metadata
        { package-name: package-name }
        {
          total-updates: u1,
          failed-updates: (if success u0 u1),
          average-risk: risk-score,
          last-update-timestamp: stacks-block-height
        }
      )
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get risk prediction by ID
(define-read-only (get-risk-prediction (prediction-id uint))
  (ok (map-get? risk-predictions { prediction-id: prediction-id }))
)

;; Get update history for a package
(define-read-only (get-update-history (package-name (string-ascii 64)) (from-version (string-ascii 32)))
  (ok (map-get? update-history { package-name: package-name, from-version: from-version }))
)

;; Get package metadata
(define-read-only (get-package-metadata (package-name (string-ascii 64)))
  (ok (map-get? package-metadata { package-name: package-name }))
)

;; Get user anxiety profile
(define-read-only (get-user-anxiety-profile (user principal))
  (ok (map-get? user-anxiety-profiles { user: user }))
)

;; Calculate current anxiety score based on historical data
(define-read-only (calculate-anxiety-score)
  (let
    (
      (total-attempts (var-get total-updates-attempted))
      (total-failures (var-get total-updates-failed))
      (failure-rate (if (> total-attempts u0)
        (/ (* total-failures u100) total-attempts)
        u0
      ))
      (global-anxiety (var-get global-anxiety-level))
    )
    (ok {
      global-anxiety-level: global-anxiety,
      failure-rate: failure-rate,
      total-predictions: (var-get total-predictions),
      assessment: (if (>= global-anxiety high-risk-threshold)
        "TIME_TO_UPDATE_YOUR_RESUME"
        (if (>= global-anxiety medium-risk-threshold)
          "PROCEED_WITH_CAUTION"
          "SURPRISINGLY_STABLE"
        )
      )
    })
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-predictions: (var-get total-predictions),
    total-updates-attempted: (var-get total-updates-attempted),
    total-updates-failed: (var-get total-updates-failed),
    global-anxiety-level: (var-get global-anxiety-level)
  })
)

;; title: breaking-change-collision-predictor
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;



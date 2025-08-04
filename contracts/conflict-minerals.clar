;; Conflict Minerals Tracking Contract
;; Verifies that components do not contain minerals that fund armed conflicts

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-COMPONENT-NOT-FOUND (err u201))
(define-constant ERR-INVALID-INPUT (err u202))
(define-constant ERR-AUDIT-EXISTS (err u203))

;; Data Variables
(define-data-var next-audit-id uint u1)

;; Data Maps
(define-map mineral-compliance
  { component-id: (string-ascii 50) }
  {
    tin-compliant: bool,
    tantalum-compliant: bool,
    tungsten-compliant: bool,
    gold-compliant: bool,
    overall-compliant: bool,
    last-audit-date: (string-ascii 20),
    auditor: principal,
    compliance-score: uint
  }
)

(define-map audit-reports
  { audit-id: uint }
  {
    component-id: (string-ascii 50),
    auditor: principal,
    audit-date: (string-ascii 20),
    findings: (string-ascii 500),
    recommendations: (string-ascii 500),
    compliance-level: uint
  }
)

(define-map authorized-auditors
  { auditor: principal }
  { authorized: bool, certification: (string-ascii 100) }
)

(define-map supplier-compliance
  { supplier: principal }
  {
    compliance-rating: uint,
    last-assessment: (string-ascii 20),
    certified-conflict-free: bool,
    assessment-count: uint
  }
)

;; Authorization Functions
(define-public (authorize-auditor
  (auditor principal)
  (certification (string-ascii 100))
)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len certification) u0) ERR-INVALID-INPUT)
    (ok (map-set authorized-auditors
      { auditor: auditor }
      { authorized: true, certification: certification }
    ))
  )
)

;; Compliance Verification Functions
(define-public (verify-mineral-compliance
  (component-id (string-ascii 50))
  (tin-compliant bool)
  (tantalum-compliant bool)
  (tungsten-compliant bool)
  (gold-compliant bool)
  (audit-date (string-ascii 20))
)
  (let ((auditor-auth (default-to { authorized: false, certification: "" }
                      (map-get? authorized-auditors { auditor: tx-sender }))))
    (begin
      (asserts! (get authorized auditor-auth) ERR-NOT-AUTHORIZED)
      (asserts! (> (len component-id) u0) ERR-INVALID-INPUT)
      (asserts! (> (len audit-date) u0) ERR-INVALID-INPUT)

      (let ((overall-compliant (and tin-compliant
                                   (and tantalum-compliant
                                       (and tungsten-compliant gold-compliant))))
            (compliance-score (+ (if tin-compliant u25 u0)
                                (+ (if tantalum-compliant u25 u0)
                                   (+ (if tungsten-compliant u25 u0)
                                      (if gold-compliant u25 u0))))))

        (map-set mineral-compliance
          { component-id: component-id }
          {
            tin-compliant: tin-compliant,
            tantalum-compliant: tantalum-compliant,
            tungsten-compliant: tungsten-compliant,
            gold-compliant: gold-compliant,
            overall-compliant: overall-compliant,
            last-audit-date: audit-date,
            auditor: tx-sender,
            compliance-score: compliance-score
          }
        )

        (ok overall-compliant)
      )
    )
  )
)

(define-public (submit-audit-report
  (component-id (string-ascii 50))
  (audit-date (string-ascii 20))
  (findings (string-ascii 500))
  (recommendations (string-ascii 500))
  (compliance-level uint)
)
  (let ((auditor-auth (default-to { authorized: false, certification: "" }
                      (map-get? authorized-auditors { auditor: tx-sender })))
        (audit-id (var-get next-audit-id)))
    (begin
      (asserts! (get authorized auditor-auth) ERR-NOT-AUTHORIZED)
      (asserts! (> (len component-id) u0) ERR-INVALID-INPUT)
      (asserts! (<= compliance-level u5) ERR-INVALID-INPUT)
      (asserts! (>= compliance-level u1) ERR-INVALID-INPUT)

      (map-set audit-reports
        { audit-id: audit-id }
        {
          component-id: component-id,
          auditor: tx-sender,
          audit-date: audit-date,
          findings: findings,
          recommendations: recommendations,
          compliance-level: compliance-level
        }
      )

      (var-set next-audit-id (+ audit-id u1))
      (ok audit-id)
    )
  )
)

(define-public (update-supplier-compliance
  (supplier principal)
  (compliance-rating uint)
  (assessment-date (string-ascii 20))
  (certified-conflict-free bool)
)
  (let ((auditor-auth (default-to { authorized: false, certification: "" }
                      (map-get? authorized-auditors { auditor: tx-sender })))
        (current-supplier (default-to
          { compliance-rating: u0, last-assessment: "", certified-conflict-free: false, assessment-count: u0 }
          (map-get? supplier-compliance { supplier: supplier }))))
    (begin
      (asserts! (get authorized auditor-auth) ERR-NOT-AUTHORIZED)
      (asserts! (<= compliance-rating u5) ERR-INVALID-INPUT)
      (asserts! (>= compliance-rating u1) ERR-INVALID-INPUT)

      (ok (map-set supplier-compliance
        { supplier: supplier }
        {
          compliance-rating: compliance-rating,
          last-assessment: assessment-date,
          certified-conflict-free: certified-conflict-free,
          assessment-count: (+ (get assessment-count current-supplier) u1)
        }
      ))
    )
  )
)

;; Read-only Functions
(define-read-only (get-mineral-compliance (component-id (string-ascii 50)))
  (map-get? mineral-compliance { component-id: component-id })
)

(define-read-only (get-audit-report (audit-id uint))
  (map-get? audit-reports { audit-id: audit-id })
)

(define-read-only (get-supplier-compliance (supplier principal))
  (map-get? supplier-compliance { supplier: supplier })
)

(define-read-only (is-auditor-authorized (auditor principal))
  (default-to false (get authorized (map-get? authorized-auditors { auditor: auditor })))
)

(define-read-only (check-component-compliance (component-id (string-ascii 50)))
  (let ((compliance (map-get? mineral-compliance { component-id: component-id })))
    (if (is-some compliance)
      (get overall-compliant (unwrap-panic compliance))
      false
    )
  )
)

(define-read-only (get-compliance-score (component-id (string-ascii 50)))
  (default-to u0 (get compliance-score (map-get? mineral-compliance { component-id: component-id })))
)

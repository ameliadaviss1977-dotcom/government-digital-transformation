(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-status (err u102))

(define-map transformation-projects
  uint
  {
    agency: (string-ascii 100),
    project-name: (string-ascii 150),
    description: (string-ascii 300),
    start-date: uint,
    target-completion: uint,
    status: (string-ascii 30),
    budget-allocated: uint
  }
)

(define-map roadmap-milestones
  { project-id: uint, milestone-id: uint }
  {
    milestone-name: (string-ascii 100),
    target-date: uint,
    completed: bool,
    completion-date: (optional uint)
  }
)

(define-map technology-assessments
  uint
  {
    current-systems: (string-ascii 200),
    proposed-tech: (string-ascii 200),
    maturity-level: uint,
    assessed-date: uint
  }
)

(define-map change-management-plans
  uint
  {
    stakeholder-count: uint,
    training-sessions: uint,
    communication-plan: (string-ascii 250),
    resistance-level: uint
  }
)

(define-data-var project-counter uint u0)

(define-public (initiate-project
  (agency (string-ascii 100))
  (project-name (string-ascii 150))
  (description (string-ascii 300))
  (start-date uint)
  (target-completion uint)
  (budget uint))
  (let ((project-id (+ (var-get project-counter) u1)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set transformation-projects project-id {
      agency: agency,
      project-name: project-name,
      description: description,
      start-date: start-date,
      target-completion: target-completion,
      status: "planning",
      budget-allocated: budget
    })
    (var-set project-counter project-id)
    (ok project-id)
  )
)

(define-public (add-milestone
  (project-id uint)
  (milestone-id uint)
  (milestone-name (string-ascii 100))
  (target-date uint))
  (let ((project (unwrap! (map-get? transformation-projects project-id) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set roadmap-milestones
      { project-id: project-id, milestone-id: milestone-id }
      { milestone-name: milestone-name, target-date: target-date, completed: false, completion-date: none }
    ))
  )
)

(define-public (complete-milestone
  (project-id uint)
  (milestone-id uint)
  (completion-date uint))
  (let (
    (milestone (unwrap! (map-get? roadmap-milestones { project-id: project-id, milestone-id: milestone-id }) err-not-found))
    (project (unwrap! (map-get? transformation-projects project-id) err-not-found))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set roadmap-milestones
      { project-id: project-id, milestone-id: milestone-id }
      (merge milestone { completed: true, completion-date: (some completion-date) })
    ))
  )
)

(define-public (record-tech-assessment
  (project-id uint)
  (current-systems (string-ascii 200))
  (proposed-tech (string-ascii 200))
  (maturity uint)
  (assessed-date uint))
  (let ((project (unwrap! (map-get? transformation-projects project-id) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set technology-assessments project-id {
      current-systems: current-systems,
      proposed-tech: proposed-tech,
      maturity-level: maturity,
      assessed-date: assessed-date
    }))
  )
)

(define-public (set-change-plan
  (project-id uint)
  (stakeholders uint)
  (training uint)
  (communication (string-ascii 250))
  (resistance uint))
  (let ((project (unwrap! (map-get? transformation-projects project-id) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set change-management-plans project-id {
      stakeholder-count: stakeholders,
      training-sessions: training,
      communication-plan: communication,
      resistance-level: resistance
    }))
  )
)

(define-public (update-project-status
  (project-id uint)
  (new-status (string-ascii 30)))
  (let ((project (unwrap! (map-get? transformation-projects project-id) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set transformation-projects project-id
      (merge project { status: new-status })
    ))
  )
)

(define-read-only (get-project (project-id uint))
  (map-get? transformation-projects project-id)
)

(define-read-only (get-milestone (project-id uint) (milestone-id uint))
  (map-get? roadmap-milestones { project-id: project-id, milestone-id: milestone-id })
)

(define-read-only (get-tech-assessment (project-id uint))
  (map-get? technology-assessments project-id)
)

(define-read-only (get-change-plan (project-id uint))
  (map-get? change-management-plans project-id)
)

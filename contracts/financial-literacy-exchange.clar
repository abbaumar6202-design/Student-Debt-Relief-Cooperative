;; Financial Literacy Exchange Contract
;; Peer education on budgeting, credit repair, and alternative education funding
;; Facilitates mentorship matching, resource sharing, and community knowledge building

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only u300)
(define-constant err-unauthorized u301)
(define-constant err-not-found u302)
(define-constant err-already-exists u303)
(define-constant err-invalid-input u304)
(define-constant err-mentor-unavailable u305)
(define-constant err-session-full u306)
(define-constant err-insufficient-rating u307)
(define-constant err-resource-unavailable u308)
(define-constant err-workshop-closed u309)

;; Data Variables
(define-data-var member-counter uint u0)
(define-data-var resource-counter uint u0)
(define-data-var workshop-counter uint u0)
(define-data-var mentorship-counter uint u0)
(define-data-var session-counter uint u0)
(define-data-var total-members uint u0)
(define-data-var total-resources uint u0)
(define-data-var total-workshops uint u0)
(define-data-var total-mentorships uint u0)

;; Data Maps
;; Member profiles for financial literacy community
(define-map members
  { member-id: uint }
  {
    user: principal,
    name: (string-ascii 100),
    experience-level: (string-ascii 20), ;; beginner, intermediate, advanced, expert
    expertise-areas: (string-ascii 200), ;; budgeting, credit-repair, investing, loans
    current-financial-goals: (string-ascii 300),
    mentorship-status: (string-ascii 20), ;; mentor, mentee, both, none
    availability-hours: (string-ascii 100),
    preferred-communication: (string-ascii 50),
    success-stories: (string-ascii 400),
    community-rating: uint, ;; 1-5 scale
    total-sessions-given: uint,
    total-sessions-attended: uint,
    registration-date: uint,
    verification-status: (string-ascii 20), ;; pending, verified, expert
    active: bool
  }
)

;; Financial literacy resource library
(define-map resources
  { resource-id: uint }
  {
    title: (string-ascii 150),
    creator: uint, ;; member-id
    resource-type: (string-ascii 50), ;; guide, template, calculator, video, article
    category: (string-ascii 50), ;; budgeting, credit, loans, investing, planning
    description: (string-ascii 400),
    content-summary: (string-ascii 500),
    difficulty-level: (string-ascii 20), ;; beginner, intermediate, advanced
    estimated-time: uint, ;; minutes to complete
    prerequisites: (string-ascii 200),
    learning-outcomes: (string-ascii 300),
    resource-url: (string-ascii 200),
    download-count: uint,
    rating: uint, ;; 1-5 scale
    rating-count: uint,
    creation-date: uint,
    last-updated: uint,
    verified: bool,
    featured: bool
  }
)

;; Educational workshops and group sessions
(define-map workshops
  { workshop-id: uint }
  {
    title: (string-ascii 150),
    facilitator: uint, ;; member-id
    co-facilitators: (list 5 uint),
    topic-category: (string-ascii 50),
    workshop-description: (string-ascii 400),
    target-audience: (string-ascii 100),
    max-participants: uint,
    current-participants: uint,
    session-format: (string-ascii 50), ;; online, in-person, hybrid
    scheduled-date: uint,
    duration-minutes: uint,
    session-materials: (string-ascii 300),
    workshop-objectives: (string-ascii 300),
    prerequisite-knowledge: (string-ascii 200),
    registration-fee: uint,
    status: (string-ascii 20), ;; planned, open, full, completed, cancelled
    participant-feedback-score: uint,
    completion-rate: uint
  }
)

;; One-on-one mentorship relationships
(define-map mentorships
  { mentorship-id: uint }
  {
    mentor-id: uint,
    mentee-id: uint,
    focus-areas: (string-ascii 200),
    mentorship-goals: (string-ascii 300),
    meeting-frequency: (string-ascii 50), ;; weekly, bi-weekly, monthly
    preferred-meeting-format: (string-ascii 50),
    start-date: uint,
    expected-duration: uint, ;; weeks
    current-status: (string-ascii 20), ;; active, paused, completed, terminated
    progress-notes: (string-ascii 400),
    milestone-achievements: (string-ascii 300),
    mentee-satisfaction: uint, ;; 1-5 scale
    mentor-satisfaction: uint, ;; 1-5 scale
    total-sessions-completed: uint,
    last-session-date: uint
  }
)

;; Individual session tracking
(define-map sessions
  { session-id: uint }
  {
    session-type: (string-ascii 20), ;; workshop, mentorship, group-study
    related-id: uint, ;; workshop-id or mentorship-id
    participants: (list 20 uint), ;; member-ids
    session-date: uint,
    duration-minutes: uint,
    topics-covered: (string-ascii 300),
    session-notes: (string-ascii 400),
    materials-shared: (string-ascii 200),
    homework-assigned: (string-ascii 200),
    participant-engagement: uint, ;; 1-5 scale
    learning-objectives-met: bool,
    follow-up-needed: bool,
    session-rating: uint
  }
)

;; Alternative funding opportunities and scholarships
(define-map funding-opportunities
  { opportunity-id: uint }
  {
    opportunity-name: (string-ascii 150),
    funding-type: (string-ascii 50), ;; scholarship, grant, work-study, loan-alternative
    provider-organization: (string-ascii 100),
    eligibility-criteria: (string-ascii 400),
    application-requirements: (string-ascii 300),
    funding-amount-range: (string-ascii 100),
    application-deadline: uint,
    academic-requirements: (string-ascii 200),
    demographic-preferences: (string-ascii 200),
    field-of-study-focus: (string-ascii 150),
    application-url: (string-ascii 200),
    contact-information: (string-ascii 200),
    success-tips: (string-ascii 300),
    submitted-by: uint, ;; member-id
    verification-status: (string-ascii 20),
    application-count: uint
  }
)

;; Member achievement and progress tracking
(define-map member-achievements
  { member-id: uint, achievement-type: (string-ascii 50) }
  {
    achievement-name: (string-ascii 100),
    description: (string-ascii 200),
    earned-date: uint,
    verification-method: (string-ascii 100),
    achievement-level: (string-ascii 20), ;; bronze, silver, gold, platinum
    points-earned: uint,
    badge-image-url: (string-ascii 150)
  }
)

;; Community discussion and Q&A forum
(define-map forum-posts
  { post-id: uint }
  {
    author-id: uint,
    post-title: (string-ascii 150),
    post-content: (string-ascii 800),
    category: (string-ascii 50),
    tags: (string-ascii 200),
    post-type: (string-ascii 20), ;; question, discussion, resource-share, success-story
    creation-date: uint,
    last-updated: uint,
    upvotes: uint,
    helpful-count: uint,
    response-count: uint,
    status: (string-ascii 20), ;; open, answered, closed
    featured: bool
  }
)

;; Public Functions

;; Register as community member
(define-public (register-member (name (string-ascii 100))
                               (experience-level (string-ascii 20))
                               (expertise-areas (string-ascii 200))
                               (financial-goals (string-ascii 300))
                               (mentorship-status (string-ascii 20))
                               (availability-hours (string-ascii 100))
                               (communication-preference (string-ascii 50)))
  (let (
    (new-member-id (+ (var-get member-counter) u1))
    (current-block stacks-block-height)
  )
    ;; Validate inputs
    (asserts! (> (len name) u0) (err err-invalid-input))
    (asserts! (> (len financial-goals) u10) (err err-invalid-input))
    ;; Register member
    (map-set members { member-id: new-member-id }
      {
        user: tx-sender,
        name: name,
        experience-level: experience-level,
        expertise-areas: expertise-areas,
        current-financial-goals: financial-goals,
        mentorship-status: mentorship-status,
        availability-hours: availability-hours,
        preferred-communication: communication-preference,
        success-stories: "",
        community-rating: u5, ;; Default good rating
        total-sessions-given: u0,
        total-sessions-attended: u0,
        registration-date: current-block,
        verification-status: "pending",
        active: true
      }
    )
    ;; Update counters
    (var-set member-counter new-member-id)
    (var-set total-members (+ (var-get total-members) u1))
    (ok new-member-id)
  )
)

;; Create educational resource
(define-public (create-resource (title (string-ascii 150))
                               (creator-id uint)
                               (resource-type (string-ascii 50))
                               (category (string-ascii 50))
                               (description (string-ascii 400))
                               (content-summary (string-ascii 500))
                               (difficulty-level (string-ascii 20))
                               (estimated-time uint)
                               (prerequisites (string-ascii 200))
                               (learning-outcomes (string-ascii 300))
                               (resource-url (string-ascii 200)))
  (let (
    (new-resource-id (+ (var-get resource-counter) u1))
    (creator (unwrap! (map-get? members { member-id: creator-id }) (err err-not-found)))
    (current-block stacks-block-height)
  )
    ;; Validate creator authority
    (asserts! (is-eq tx-sender (get user creator)) (err err-unauthorized))
    (asserts! (get active creator) (err err-not-found))
    (asserts! (> (len title) u0) (err err-invalid-input))
    ;; Create resource
    (map-set resources { resource-id: new-resource-id }
      {
        title: title,
        creator: creator-id,
        resource-type: resource-type,
        category: category,
        description: description,
        content-summary: content-summary,
        difficulty-level: difficulty-level,
        estimated-time: estimated-time,
        prerequisites: prerequisites,
        learning-outcomes: learning-outcomes,
        resource-url: resource-url,
        download-count: u0,
        rating: u5, ;; Default rating
        rating-count: u0,
        creation-date: current-block,
        last-updated: current-block,
        verified: false,
        featured: false
      }
    )
    ;; Update counters
    (var-set resource-counter new-resource-id)
    (var-set total-resources (+ (var-get total-resources) u1))
    (ok new-resource-id)
  )
)

;; Schedule educational workshop
(define-public (create-workshop (title (string-ascii 150))
                               (facilitator-id uint)
                               (topic-category (string-ascii 50))
                               (description (string-ascii 400))
                               (target-audience (string-ascii 100))
                               (max-participants uint)
                               (session-format (string-ascii 50))
                               (scheduled-date uint)
                               (duration-minutes uint)
                               (materials (string-ascii 300))
                               (objectives (string-ascii 300))
                               (prerequisites (string-ascii 200))
                               (registration-fee uint))
  (let (
    (new-workshop-id (+ (var-get workshop-counter) u1))
    (facilitator (unwrap! (map-get? members { member-id: facilitator-id }) (err err-not-found)))
    (current-block stacks-block-height)
  )
    ;; Validate facilitator qualifications
    (asserts! (is-eq tx-sender (get user facilitator)) (err err-unauthorized))
    (asserts! (get active facilitator) (err err-not-found))
    (asserts! (or (is-eq (get experience-level facilitator) "advanced") (is-eq (get experience-level facilitator) "expert")) (err err-insufficient-rating))
    (asserts! (> max-participants u0) (err err-invalid-input))
    ;; Create workshop
    (map-set workshops { workshop-id: new-workshop-id }
      {
        title: title,
        facilitator: facilitator-id,
        co-facilitators: (list),
        topic-category: topic-category,
        workshop-description: description,
        target-audience: target-audience,
        max-participants: max-participants,
        current-participants: u0,
        session-format: session-format,
        scheduled-date: scheduled-date,
        duration-minutes: duration-minutes,
        session-materials: materials,
        workshop-objectives: objectives,
        prerequisite-knowledge: prerequisites,
        registration-fee: registration-fee,
        status: "planned",
        participant-feedback-score: u0,
        completion-rate: u0
      }
    )
    ;; Update counters
    (var-set workshop-counter new-workshop-id)
    (var-set total-workshops (+ (var-get total-workshops) u1))
    (ok new-workshop-id)
  )
)

;; Request mentorship relationship
(define-public (request-mentorship (mentor-id uint)
                                  (mentee-id uint)
                                  (focus-areas (string-ascii 200))
                                  (goals (string-ascii 300))
                                  (meeting-frequency (string-ascii 50))
                                  (meeting-format (string-ascii 50))
                                  (expected-duration uint))
  (let (
    (mentor (unwrap! (map-get? members { member-id: mentor-id }) (err err-not-found)))
    (mentee (unwrap! (map-get? members { member-id: mentee-id }) (err err-not-found)))
    (new-mentorship-id (+ (var-get mentorship-counter) u1))
    (current-block stacks-block-height)
  )
    ;; Validate mentorship request
    (asserts! (is-eq tx-sender (get user mentee)) (err err-unauthorized))
    (asserts! (get active mentor) (err err-not-found))
    (asserts! (get active mentee) (err err-not-found))
    (asserts! (or (is-eq (get mentorship-status mentor) "mentor") (is-eq (get mentorship-status mentor) "both")) (err err-mentor-unavailable))
    (asserts! (or (is-eq (get mentorship-status mentee) "mentee") (is-eq (get mentorship-status mentee) "both")) (err err-unauthorized))
    ;; Create mentorship relationship
    (map-set mentorships { mentorship-id: new-mentorship-id }
      {
        mentor-id: mentor-id,
        mentee-id: mentee-id,
        focus-areas: focus-areas,
        mentorship-goals: goals,
        meeting-frequency: meeting-frequency,
        preferred-meeting-format: meeting-format,
        start-date: current-block,
        expected-duration: expected-duration,
        current-status: "active",
        progress-notes: "",
        milestone-achievements: "",
        mentee-satisfaction: u0,
        mentor-satisfaction: u0,
        total-sessions-completed: u0,
        last-session-date: u0
      }
    )
    ;; Update counters
    (var-set mentorship-counter new-mentorship-id)
    (var-set total-mentorships (+ (var-get total-mentorships) u1))
    (ok new-mentorship-id)
  )
)

;; Record completed session
(define-public (record-session (session-type (string-ascii 20))
                              (related-id uint)
                              (participants-list (list 20 uint))
                              (duration-minutes uint)
                              (topics-covered (string-ascii 300))
                              (session-notes (string-ascii 400))
                              (materials-shared (string-ascii 200))
                              (engagement-rating uint)
                              (objectives-met bool))
  (let (
    (new-session-id (+ (var-get session-counter) u1))
    (current-block stacks-block-height)
  )
    ;; Validate session recording
    (asserts! (>= engagement-rating u1) (err err-invalid-input))
    (asserts! (<= engagement-rating u5) (err err-invalid-input))
    (asserts! (> duration-minutes u0) (err err-invalid-input))
    ;; Record session
    (map-set sessions { session-id: new-session-id }
      {
        session-type: session-type,
        related-id: related-id,
        participants: participants-list,
        session-date: current-block,
        duration-minutes: duration-minutes,
        topics-covered: topics-covered,
        session-notes: session-notes,
        materials-shared: materials-shared,
        homework-assigned: "",
        participant-engagement: engagement-rating,
        learning-objectives-met: objectives-met,
        follow-up-needed: false,
        session-rating: engagement-rating
      }
    )
    ;; Update session counter
    (var-set session-counter new-session-id)
    (ok new-session-id)
  )
)

;; Submit funding opportunity
(define-public (submit-funding-opportunity (opportunity-name (string-ascii 150))
                                          (funding-type (string-ascii 50))
                                          (provider-org (string-ascii 100))
                                          (eligibility-criteria (string-ascii 400))
                                          (requirements (string-ascii 300))
                                          (amount-range (string-ascii 100))
                                          (deadline uint)
                                          (academic-reqs (string-ascii 200))
                                          (demographic-prefs (string-ascii 200))
                                          (field-focus (string-ascii 150))
                                          (application-url (string-ascii 200))
                                          (contact-info (string-ascii 200))
                                          (success-tips (string-ascii 300))
                                          (submitter-id uint))
  (let (
    (new-opportunity-id (+ (var-get resource-counter) u1))
    (submitter (unwrap! (map-get? members { member-id: submitter-id }) (err err-not-found)))
    (current-block stacks-block-height)
  )
    ;; Validate submission
    (asserts! (is-eq tx-sender (get user submitter)) (err err-unauthorized))
    (asserts! (get active submitter) (err err-not-found))
    (asserts! (> (len opportunity-name) u0) (err err-invalid-input))
    ;; Submit opportunity
    (map-set funding-opportunities { opportunity-id: new-opportunity-id }
      {
        opportunity-name: opportunity-name,
        funding-type: funding-type,
        provider-organization: provider-org,
        eligibility-criteria: eligibility-criteria,
        application-requirements: requirements,
        funding-amount-range: amount-range,
        application-deadline: deadline,
        academic-requirements: academic-reqs,
        demographic-preferences: demographic-prefs,
        field-of-study-focus: field-focus,
        application-url: application-url,
        contact-information: contact-info,
        success-tips: success-tips,
        submitted-by: submitter-id,
        verification-status: "pending",
        application-count: u0
      }
    )
    (var-set resource-counter new-opportunity-id)
    (ok new-opportunity-id)
  )
)

;; Rate resource or member
(define-public (submit-rating (target-type (string-ascii 20)) ;; resource, member, workshop
                             (target-id uint)
                             (rating uint)
                             (reviewer-id uint))
  (let (
    (reviewer (unwrap! (map-get? members { member-id: reviewer-id }) (err err-not-found)))
  )
    ;; Validate rating submission
    (asserts! (is-eq tx-sender (get user reviewer)) (err err-unauthorized))
    (asserts! (get active reviewer) (err err-not-found))
    (asserts! (>= rating u1) (err err-invalid-input))
    (asserts! (<= rating u5) (err err-invalid-input))
    ;; Process rating based on type
    (if (is-eq target-type "resource")
      (match (map-get? resources { resource-id: target-id })
        resource (map-set resources { resource-id: target-id }
                   (merge resource {
                     rating: (calculate-new-rating (get rating resource) (get rating-count resource) rating),
                     rating-count: (+ (get rating-count resource) u1)
                   })
                 )
        false
      )
      true
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get member profile
(define-read-only (get-member (member-id uint))
  (map-get? members { member-id: member-id })
)

;; Get resource details
(define-read-only (get-resource (resource-id uint))
  (map-get? resources { resource-id: resource-id })
)

;; Get workshop information
(define-read-only (get-workshop (workshop-id uint))
  (map-get? workshops { workshop-id: workshop-id })
)

;; Get mentorship details
(define-read-only (get-mentorship (mentorship-id uint))
  (map-get? mentorships { mentorship-id: mentorship-id })
)

;; Get session record
(define-read-only (get-session (session-id uint))
  (map-get? sessions { session-id: session-id })
)

;; Get funding opportunity
(define-read-only (get-funding-opportunity (opportunity-id uint))
  (map-get? funding-opportunities { opportunity-id: opportunity-id })
)

;; Get platform statistics
(define-read-only (get-platform-statistics)
  {
    total-members: (var-get total-members),
    total-resources: (var-get total-resources),
    total-workshops: (var-get total-workshops),
    total-mentorships: (var-get total-mentorships),
    total-sessions: (var-get session-counter)
  }
)

;; Search resources by category
(define-read-only (search-resources-by-category (category (string-ascii 50)))
  ;; Simplified search - would implement filtering in full version
  {
    message: "Use get-resource for individual resource details",
    total-resources: (var-get total-resources)
  }
)

;; Private Functions

;; Calculate new average rating
(define-private (calculate-new-rating (current-rating uint) (rating-count uint) (new-rating uint))
  (let (
    (total-points (+ (* current-rating rating-count) new-rating))
    (new-count (+ rating-count u1))
  )
    (/ total-points new-count)
  )
)

;; Validate member expertise level
(define-private (validate-expertise-level (member-id uint) (required-level (string-ascii 20)))
  (match (map-get? members { member-id: member-id })
    member (let (
             (level (get experience-level member))
           )
           (or (is-eq level "expert")
               (and (is-eq required-level "advanced") (is-eq level "advanced"))
               (and (is-eq required-level "intermediate") (or (is-eq level "intermediate") (is-eq level "advanced")))
               (is-eq required-level "beginner")
           )
         )
    false
  )
)

;; Check mentorship compatibility
(define-private (check-mentorship-compatibility (mentor-id uint) (mentee-id uint))
  (match (map-get? members { member-id: mentor-id })
    mentor (match (map-get? members { member-id: mentee-id })
             mentee (let (
                      (mentor-level (get experience-level mentor))
                      (mentee-level (get experience-level mentee))
                    )
                    (and (or (is-eq mentor-level "advanced") (is-eq mentor-level "expert"))
                         (or (is-eq mentee-level "beginner") (is-eq mentee-level "intermediate"))
                    )
                  )
             false
           )
    false
  )
)

;; Calculate session impact score
(define-private (calculate-session-impact (participant-count uint) (engagement-rating uint) (objectives-met bool))
  (let (
    (base-score (* participant-count engagement-rating))
    (objective-bonus (if objectives-met u10 u0))
  )
    (+ base-score objective-bonus)
  )
)

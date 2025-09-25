;; Debt Negotiation Platform Contract
;; Collective bargaining and group leverage for student loan modification and forgiveness programs
;; Facilitates group formation, negotiation coordination, and outcome tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only u200)
(define-constant err-unauthorized u201)
(define-constant err-not-found u202)
(define-constant err-already-exists u203)
(define-constant err-invalid-input u204)
(define-constant err-insufficient-members u205)
(define-constant err-negotiation-closed u206)
(define-constant err-already-joined u207)
(define-constant err-min-debt-not-met u208)
(define-constant err-group-full u209)

;; Data Variables
(define-data-var negotiation-group-counter uint u0)
(define-data-var member-counter uint u0)
(define-data-var settlement-counter uint u0)
(define-data-var total-groups uint u0)
(define-data-var total-members uint u0)
(define-data-var total-debt-reduced uint u0)
(define-data-var platform-fee-rate uint u250) ;; 2.5% in basis points

;; Data Maps
;; Member registration and profile management
(define-map members
  { member-id: uint }
  {
    user: principal,
    name: (string-ascii 100),
    email: (string-ascii 150),
    total-debt-amount: uint,
    loan-types: (string-ascii 200), ;; federal, private, mixed
    credit-score-range: (string-ascii 20), ;; poor, fair, good, excellent
    employment-status: (string-ascii 50),
    monthly-income: uint,
    registration-date: uint,
    verification-status: (string-ascii 20), ;; pending, verified, rejected
    active-groups: (list 10 uint),
    total-savings: uint,
    active: bool
  }
)

;; Negotiation group formation and management
(define-map negotiation-groups
  { group-id: uint }
  {
    group-name: (string-ascii 100),
    organizer: uint, ;; member-id
    loan-type-focus: (string-ascii 50),
    min-debt-threshold: uint,
    max-members: uint,
    current-members: uint,
    total-group-debt: uint,
    negotiation-target: (string-ascii 200),
    status: (string-ascii 30), ;; forming, active, negotiating, completed
    formation-date: uint,
    negotiation-start-date: uint,
    target-completion-date: uint,
    legal-representation: (optional principal),
    group-strategy: (string-ascii 300),
    success-metrics: (string-ascii 200)
  }
)

;; Group membership tracking
(define-map group-memberships
  { group-id: uint, member-id: uint }
  {
    join-date: uint,
    member-debt-amount: uint,
    loan-details: (string-ascii 250),
    negotiation-priorities: (string-ascii 200),
    commitment-level: (string-ascii 20), ;; basic, standard, premium
    contribution-amount: uint,
    status: (string-ascii 20), ;; active, suspended, withdrawn
    expected-savings: uint
  }
)

;; Negotiation tracking and progress
(define-map negotiations
  { negotiation-id: uint }
  {
    group-id: uint,
    lender-name: (string-ascii 100),
    negotiation-type: (string-ascii 50), ;; modification, forgiveness, consolidation
    original-terms: (string-ascii 300),
    proposed-terms: (string-ascii 300),
    current-status: (string-ascii 30), ;; initiated, in-progress, agreed, rejected
    start-date: uint,
    last-update-date: uint,
    negotiator-principal: (optional principal),
    member-vote-count: uint,
    members-approved: uint,
    estimated-total-savings: uint,
    negotiation-notes: (string-ascii 500)
  }
)

;; Settlement and outcome tracking
(define-map settlements
  { settlement-id: uint }
  {
    negotiation-id: uint,
    group-id: uint,
    settlement-type: (string-ascii 50),
    final-terms: (string-ascii 400),
    total-debt-forgiven: uint,
    total-interest-reduction: uint,
    payment-plan-changes: (string-ascii 200),
    settlement-date: uint,
    implementation-date: uint,
    affected-members: uint,
    average-savings-per-member: uint,
    platform-fee-collected: uint,
    success-rating: uint, ;; 1-10 scale
    testimonials: (string-ascii 300)
  }
)

;; Legal and professional service coordination
(define-map service-providers
  { provider-id: uint }
  {
    provider-type: (string-ascii 50), ;; attorney, financial-advisor, negotiator
    name: (string-ascii 100),
    credentials: (string-ascii 200),
    specialization: (string-ascii 150),
    success-rate: uint,
    fee-structure: (string-ascii 200),
    availability: bool,
    contact-info: (string-ascii 150),
    rating: uint, ;; 1-5 scale
    cases-handled: uint
  }
)

;; Member voting and decision tracking
(define-map member-votes
  { negotiation-id: uint, member-id: uint }
  {
    vote: (string-ascii 20), ;; approve, reject, abstain
    vote-date: uint,
    vote-weight: uint,
    comments: (string-ascii 200)
  }
)

;; Public Functions

;; Register as a new member
(define-public (register-member (name (string-ascii 100))
                               (email (string-ascii 150))
                               (total-debt-amount uint)
                               (loan-types (string-ascii 200))
                               (credit-score-range (string-ascii 20))
                               (employment-status (string-ascii 50))
                               (monthly-income uint))
  (let (
    (new-member-id (+ (var-get member-counter) u1))
    (current-block stacks-block-height)
  )
    ;; Validate inputs
    (asserts! (> (len name) u0) (err err-invalid-input))
    (asserts! (> total-debt-amount u0) (err err-invalid-input))
    ;; Register member
    (map-set members { member-id: new-member-id }
      {
        user: tx-sender,
        name: name,
        email: email,
        total-debt-amount: total-debt-amount,
        loan-types: loan-types,
        credit-score-range: credit-score-range,
        employment-status: employment-status,
        monthly-income: monthly-income,
        registration-date: current-block,
        verification-status: "pending",
        active-groups: (list),
        total-savings: u0,
        active: true
      }
    )
    ;; Update counters
    (var-set member-counter new-member-id)
    (var-set total-members (+ (var-get total-members) u1))
    (ok new-member-id)
  )
)

;; Create a new negotiation group
(define-public (create-negotiation-group (group-name (string-ascii 100))
                                        (organizer-id uint)
                                        (loan-type-focus (string-ascii 50))
                                        (min-debt-threshold uint)
                                        (max-members uint)
                                        (negotiation-target (string-ascii 200))
                                        (group-strategy (string-ascii 300)))
  (let (
    (new-group-id (+ (var-get negotiation-group-counter) u1))
    (organizer (unwrap! (map-get? members { member-id: organizer-id }) (err err-not-found)))
    (current-block stacks-block-height)
    (target-date (+ current-block u8640)) ;; 60 days from now
  )
    ;; Validate organizer authority
    (asserts! (is-eq tx-sender (get user organizer)) (err err-unauthorized))
    (asserts! (get active organizer) (err err-not-found))
    (asserts! (> max-members u1) (err err-invalid-input))
    ;; Create group
    (map-set negotiation-groups { group-id: new-group-id }
      {
        group-name: group-name,
        organizer: organizer-id,
        loan-type-focus: loan-type-focus,
        min-debt-threshold: min-debt-threshold,
        max-members: max-members,
        current-members: u0,
        total-group-debt: u0,
        negotiation-target: negotiation-target,
        status: "forming",
        formation-date: current-block,
        negotiation-start-date: u0,
        target-completion-date: target-date,
        legal-representation: none,
        group-strategy: group-strategy,
        success-metrics: ""
      }
    )
    ;; Update counters
    (var-set negotiation-group-counter new-group-id)
    (var-set total-groups (+ (var-get total-groups) u1))
    (ok new-group-id)
  )
)

;; Join a negotiation group
(define-public (join-negotiation-group (group-id uint)
                                      (member-id uint)
                                      (member-debt-amount uint)
                                      (loan-details (string-ascii 250))
                                      (negotiation-priorities (string-ascii 200))
                                      (commitment-level (string-ascii 20))
                                      (contribution-amount uint))
  (let (
    (group (unwrap! (map-get? negotiation-groups { group-id: group-id }) (err err-not-found)))
    (member (unwrap! (map-get? members { member-id: member-id }) (err err-not-found)))
    (current-block stacks-block-height)
  )
    ;; Validate joining conditions
    (asserts! (is-eq tx-sender (get user member)) (err err-unauthorized))
    (asserts! (get active member) (err err-not-found))
    (asserts! (is-eq (get status group) "forming") (err err-negotiation-closed))
    (asserts! (< (get current-members group) (get max-members group)) (err err-group-full))
    (asserts! (>= member-debt-amount (get min-debt-threshold group)) (err err-min-debt-not-met))
    ;; Check if already a member
    (asserts! (is-none (map-get? group-memberships { group-id: group-id, member-id: member-id })) (err err-already-joined))
    ;; Add to group
    (map-set group-memberships { group-id: group-id, member-id: member-id }
      {
        join-date: current-block,
        member-debt-amount: member-debt-amount,
        loan-details: loan-details,
        negotiation-priorities: negotiation-priorities,
        commitment-level: commitment-level,
        contribution-amount: contribution-amount,
        status: "active",
        expected-savings: (calculate-expected-savings member-debt-amount commitment-level)
      }
    )
    ;; Update group statistics
    (map-set negotiation-groups { group-id: group-id }
      (merge group {
        current-members: (+ (get current-members group) u1),
        total-group-debt: (+ (get total-group-debt group) member-debt-amount)
      })
    )
    (ok true)
  )
)

;; Start formal negotiation process
(define-public (initiate-negotiation (group-id uint)
                                    (lender-name (string-ascii 100))
                                    (negotiation-type (string-ascii 50))
                                    (original-terms (string-ascii 300))
                                    (proposed-terms (string-ascii 300))
                                    (legal-rep (optional principal)))
  (let (
    (group (unwrap! (map-get? negotiation-groups { group-id: group-id }) (err err-not-found)))
    (new-negotiation-id (+ (var-get settlement-counter) u1))
    (current-block stacks-block-height)
  )
    ;; Validate initiation authority (organizer only)
    (asserts! (is-authorized-organizer group-id tx-sender) (err err-unauthorized))
    (asserts! (is-eq (get status group) "forming") (err err-negotiation-closed))
    (asserts! (>= (get current-members group) u3) (err err-insufficient-members))
    ;; Create negotiation record
    (map-set negotiations { negotiation-id: new-negotiation-id }
      {
        group-id: group-id,
        lender-name: lender-name,
        negotiation-type: negotiation-type,
        original-terms: original-terms,
        proposed-terms: proposed-terms,
        current-status: "initiated",
        start-date: current-block,
        last-update-date: current-block,
        negotiator-principal: legal-rep,
        member-vote-count: u0,
        members-approved: u0,
        estimated-total-savings: u0,
        negotiation-notes: ""
      }
    )
    ;; Update group status
    (map-set negotiation-groups { group-id: group-id }
      (merge group {
        status: "negotiating",
        negotiation-start-date: current-block,
        legal-representation: legal-rep
      })
    )
    (var-set settlement-counter new-negotiation-id)
    (ok new-negotiation-id)
  )
)

;; Vote on negotiation proposal
(define-public (vote-on-negotiation (negotiation-id uint)
                                   (member-id uint)
                                   (vote (string-ascii 20))
                                   (comments (string-ascii 200)))
  (let (
    (negotiation (unwrap! (map-get? negotiations { negotiation-id: negotiation-id }) (err err-not-found)))
    (member (unwrap! (map-get? members { member-id: member-id }) (err err-not-found)))
    (membership (unwrap! (map-get? group-memberships { group-id: (get group-id negotiation), member-id: member-id }) (err err-unauthorized)))
    (current-block stacks-block-height)
    (vote-weight (calculate-vote-weight (get member-debt-amount membership)))
  )
    ;; Validate voting eligibility
    (asserts! (is-eq tx-sender (get user member)) (err err-unauthorized))
    (asserts! (is-eq (get status membership) "active") (err err-unauthorized))
    (asserts! (or (is-eq (get current-status negotiation) "initiated") (is-eq (get current-status negotiation) "in-progress")) (err err-negotiation-closed))
    ;; Record vote
    (map-set member-votes { negotiation-id: negotiation-id, member-id: member-id }
      {
        vote: vote,
        vote-date: current-block,
        vote-weight: vote-weight,
        comments: comments
      }
    )
    ;; Update negotiation vote counts
    (map-set negotiations { negotiation-id: negotiation-id }
      (merge negotiation {
        member-vote-count: (+ (get member-vote-count negotiation) u1),
        members-approved: (if (is-eq vote "approve") (+ (get members-approved negotiation) u1) (get members-approved negotiation)),
        last-update-date: current-block
      })
    )
    (ok true)
  )
)

;; Finalize settlement
(define-public (finalize-settlement (negotiation-id uint)
                                  (settlement-type (string-ascii 50))
                                  (final-terms (string-ascii 400))
                                  (total-debt-forgiven uint)
                                  (total-interest-reduction uint)
                                  (payment-plan-changes (string-ascii 200))
                                  (success-rating uint))
  (let (
    (negotiation (unwrap! (map-get? negotiations { negotiation-id: negotiation-id }) (err err-not-found)))
    (group (unwrap! (map-get? negotiation-groups { group-id: (get group-id negotiation) }) (err err-not-found)))
    (new-settlement-id (+ (var-get settlement-counter) u1))
    (current-block stacks-block-height)
    (total-savings (+ total-debt-forgiven total-interest-reduction))
    (platform-fee (/ (* total-savings (var-get platform-fee-rate)) u10000))
  )
    ;; Validate finalization authority
    (asserts! (is-authorized-organizer (get group-id negotiation) tx-sender) (err err-unauthorized))
    (asserts! (>= success-rating u1) (err err-invalid-input))
    (asserts! (<= success-rating u10) (err err-invalid-input))
    ;; Create settlement record
    (map-set settlements { settlement-id: new-settlement-id }
      {
        negotiation-id: negotiation-id,
        group-id: (get group-id negotiation),
        settlement-type: settlement-type,
        final-terms: final-terms,
        total-debt-forgiven: total-debt-forgiven,
        total-interest-reduction: total-interest-reduction,
        payment-plan-changes: payment-plan-changes,
        settlement-date: current-block,
        implementation-date: (+ current-block u1440), ;; 10 days implementation
        affected-members: (get current-members group),
        average-savings-per-member: (/ total-savings (get current-members group)),
        platform-fee-collected: platform-fee,
        success-rating: success-rating,
        testimonials: ""
      }
    )
    ;; Update global statistics
    (var-set total-debt-reduced (+ (var-get total-debt-reduced) total-savings))
    ;; Update group and negotiation status
    (map-set negotiation-groups { group-id: (get group-id negotiation) }
      (merge group { status: "completed" })
    )
    (map-set negotiations { negotiation-id: negotiation-id }
      (merge negotiation { current-status: "agreed" })
    )
    (var-set settlement-counter new-settlement-id)
    (ok new-settlement-id)
  )
)

;; Read-only Functions

;; Get member details
(define-read-only (get-member (member-id uint))
  (map-get? members { member-id: member-id })
)

;; Get negotiation group details
(define-read-only (get-negotiation-group (group-id uint))
  (map-get? negotiation-groups { group-id: group-id })
)

;; Get group membership details
(define-read-only (get-group-membership (group-id uint) (member-id uint))
  (map-get? group-memberships { group-id: group-id, member-id: member-id })
)

;; Get negotiation details
(define-read-only (get-negotiation (negotiation-id uint))
  (map-get? negotiations { negotiation-id: negotiation-id })
)

;; Get settlement details
(define-read-only (get-settlement (settlement-id uint))
  (map-get? settlements { settlement-id: settlement-id })
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  {
    total-groups: (var-get total-groups),
    total-members: (var-get total-members),
    total-debt-reduced: (var-get total-debt-reduced),
    active-groups: (var-get negotiation-group-counter),
    platform-fee-rate: (var-get platform-fee-rate)
  }
)

;; Private Functions

;; Calculate expected savings based on debt amount and commitment
(define-private (calculate-expected-savings (debt-amount uint) (commitment-level (string-ascii 20)))
  (let (
    (base-reduction-rate (if (is-eq commitment-level "premium") u25 
                            (if (is-eq commitment-level "standard") u20 u15))) ;; percentage
  )
    (/ (* debt-amount base-reduction-rate) u100)
  )
)

;; Calculate vote weight based on debt amount
(define-private (calculate-vote-weight (debt-amount uint))
  (let (
    (weight-factor (/ debt-amount u1000)) ;; Every $1000 = 1 vote weight point
  )
    (+ u1 weight-factor) ;; Minimum weight of 1
  )
)

;; Check if user is authorized organizer for group
(define-private (is-authorized-organizer (group-id uint) (user principal))
  (match (map-get? negotiation-groups { group-id: group-id })
    group (match (map-get? members { member-id: (get organizer group) })
            organizer (is-eq user (get user organizer))
            false
          )
    false
  )
)

;; Validate member eligibility for group
(define-private (validate-member-eligibility (member-id uint) (group-id uint))
  (match (map-get? members { member-id: member-id })
    member (match (map-get? negotiation-groups { group-id: group-id })
             group (and (get active member)
                       (>= (get total-debt-amount member) (get min-debt-threshold group)))
             false
           )
    false
  )
)

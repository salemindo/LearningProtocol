;; title: LearningProtocol
;; version: 1.0.0
;; summary: Learning coordination platform for educational content selection and academic standards governance
;; description: Enables student-faculty collaboration and syllabus evolution voting with role-based participation

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-role (err u102))
(define-constant err-already-registered (err u103))
(define-constant err-not-registered (err u104))
(define-constant err-proposal-not-found (err u105))
(define-constant err-already-voted (err u106))
(define-constant err-voting-closed (err u107))
(define-constant err-invalid-status (err u108))
(define-constant err-insufficient-votes (err u109))

;; Role types
(define-constant role-student u1)
(define-constant role-faculty u2)
(define-constant role-admin u3)

;; Proposal types
(define-constant proposal-content u1)
(define-constant proposal-syllabus u2)
(define-constant proposal-standard u3)

;; Proposal status
(define-constant status-active u1)
(define-constant status-passed u2)
(define-constant status-rejected u3)
(define-constant status-executed u4)

;; data vars
(define-data-var proposal-nonce uint u0)
(define-data-var min-voting-period uint u144) ;; ~1 day in blocks (10 min blocks)
(define-data-var quorum-percentage uint u30) ;; 30% quorum required

;; data maps

;; Track registered users and their roles
(define-map users
    principal
    {
        role: uint,
        registered-at: uint,
        active: bool
    }
)

;; Educational content proposals
(define-map proposals
    uint
    {
        proposer: principal,
        title: (string-ascii 100),
        description: (string-utf8 500),
        proposal-type: uint,
        created-at: uint,
        voting-end: uint,
        status: uint,
        votes-for: uint,
        votes-against: uint,
        executed: bool
    }
)

;; Track individual votes
(define-map votes
    { proposal-id: uint, voter: principal }
    {
        vote: bool,
        voted-at: uint
    }
)

;; Course syllabi tracking
(define-map syllabi
    uint
    {
        course-id: (string-ascii 50),
        version: uint,
        content-hash: (string-ascii 64),
        approved-by: principal,
        approved-at: uint
    }
)

;; Academic standards
(define-map standards
    uint
    {
        standard-name: (string-ascii 100),
        description: (string-utf8 300),
        enforced: bool,
        created-at: uint
    }
)

(define-data-var syllabus-nonce uint u0)
(define-data-var standard-nonce uint u0)

;; read only functions

(define-read-only (get-user (user principal))
    (map-get? users user)
)

(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes { proposal-id: proposal-id, voter: voter })
)

(define-read-only (get-syllabus (syllabus-id uint))
    (map-get? syllabi syllabus-id)
)

(define-read-only (get-standard (standard-id uint))
    (map-get? standards standard-id)
)

(define-read-only (get-proposal-count)
    (var-get proposal-nonce)
)

(define-read-only (is-voting-open (proposal-id uint))
    (match (get-proposal proposal-id)
        proposal (and
            (is-eq (get status proposal) status-active)
            (< stacks-block-height (get voting-end proposal))
        )
        false
    )
)

(define-read-only (has-voted (proposal-id uint) (voter principal))
    (is-some (get-vote proposal-id voter))
)

(define-read-only (calculate-vote-result (proposal-id uint))
    (match (get-proposal proposal-id)
        proposal
        (let
            (
                (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
                (votes-for (get votes-for proposal))
            )
            {
                total: total-votes,
                for: votes-for,
                against: (get votes-against proposal),
                passed: (> votes-for (get votes-against proposal))
            }
        )
        { total: u0, for: u0, against: u0, passed: false }
    )
)

;; public functions

;; Register a user with a specific role
(define-public (register-user (role uint))
    (let
        (
            (sender tx-sender)
        )
        (asserts! (or (is-eq role role-student) (is-eq role role-faculty) (is-eq role role-admin)) err-invalid-role)
        (asserts! (is-none (get-user sender)) err-already-registered)

        (ok (map-set users sender {
            role: role,
            registered-at: stacks-block-height,
            active: true
        }))
    )
)

;; Update user role (admin only)
(define-public (update-user-role (user principal) (new-role uint))
    (let
        (
            (caller-info (unwrap! (get-user tx-sender) err-not-registered))
        )
        (asserts! (is-eq (get role caller-info) role-admin) err-not-authorized)
        (asserts! (is-some (get-user user)) err-not-registered)
        (asserts! (or (is-eq new-role role-student) (is-eq new-role role-faculty) (is-eq new-role role-admin)) err-invalid-role)

        (ok (map-set users user (merge (unwrap-panic (get-user user)) { role: new-role })))
    )
)

;; Create a new proposal
(define-public (create-proposal
    (title (string-ascii 100))
    (description (string-utf8 500))
    (proposal-type uint)
)
    (let
        (
            (sender tx-sender)
            (user-info (unwrap! (get-user sender) err-not-registered))
            (proposal-id (+ (var-get proposal-nonce) u1))
            (voting-end (+ stacks-block-height (var-get min-voting-period)))
        )
        (asserts! (get active user-info) err-not-authorized)
        (asserts! (or
            (is-eq proposal-type proposal-content)
            (is-eq proposal-type proposal-syllabus)
            (is-eq proposal-type proposal-standard)
        ) err-invalid-status)

        (map-set proposals proposal-id {
            proposer: sender,
            title: title,
            description: description,
            proposal-type: proposal-type,
            created-at: stacks-block-height,
            voting-end: voting-end,
            status: status-active,
            votes-for: u0,
            votes-against: u0,
            executed: false
        })

        (var-set proposal-nonce proposal-id)
        (ok proposal-id)
    )
)

;; Cast a vote on a proposal
(define-public (vote (proposal-id uint) (support bool))
    (let
        (
            (sender tx-sender)
            (user-info (unwrap! (get-user sender) err-not-registered))
            (proposal (unwrap! (get-proposal proposal-id) err-proposal-not-found))
        )
        (asserts! (get active user-info) err-not-authorized)
        (asserts! (is-none (get-vote proposal-id sender)) err-already-voted)
        (asserts! (is-voting-open proposal-id) err-voting-closed)

        ;; Record the vote
        (map-set votes
            { proposal-id: proposal-id, voter: sender }
            { vote: support, voted-at: stacks-block-height }
        )

        ;; Update vote counts
        (map-set proposals proposal-id
            (merge proposal {
                votes-for: (if support (+ (get votes-for proposal) u1) (get votes-for proposal)),
                votes-against: (if support (get votes-against proposal) (+ (get votes-against proposal) u1))
            })
        )

        (ok true)
    )
)

;; Finalize a proposal after voting period ends
(define-public (finalize-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (get-proposal proposal-id) err-proposal-not-found))
            (result (calculate-vote-result proposal-id))
        )
        (asserts! (>= stacks-block-height (get voting-end proposal)) err-voting-closed)
        (asserts! (is-eq (get status proposal) status-active) err-invalid-status)

        (ok (map-set proposals proposal-id
            (merge proposal {
                status: (if (get passed result) status-passed status-rejected)
            })
        ))
    )
)

;; Execute a passed proposal (faculty/admin only)
(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (sender tx-sender)
            (user-info (unwrap! (get-user sender) err-not-registered))
            (proposal (unwrap! (get-proposal proposal-id) err-proposal-not-found))
        )
        (asserts! (or
            (is-eq (get role user-info) role-faculty)
            (is-eq (get role user-info) role-admin)
        ) err-not-authorized)
        (asserts! (is-eq (get status proposal) status-passed) err-invalid-status)
        (asserts! (not (get executed proposal)) err-invalid-status)

        (map-set proposals proposal-id
            (merge proposal {
                status: status-executed,
                executed: true
            })
        )

        (ok true)
    )
)

;; Approve and store a syllabus version
(define-public (approve-syllabus
    (course-id (string-ascii 50))
    (content-hash (string-ascii 64))
)
    (let
        (
            (sender tx-sender)
            (user-info (unwrap! (get-user sender) err-not-registered))
            (syllabus-id (+ (var-get syllabus-nonce) u1))
        )
        (asserts! (or
            (is-eq (get role user-info) role-faculty)
            (is-eq (get role user-info) role-admin)
        ) err-not-authorized)

        (map-set syllabi syllabus-id {
            course-id: course-id,
            version: syllabus-id,
            content-hash: content-hash,
            approved-by: sender,
            approved-at: stacks-block-height
        })

        (var-set syllabus-nonce syllabus-id)
        (ok syllabus-id)
    )
)

;; Create an academic standard
(define-public (create-standard
    (standard-name (string-ascii 100))
    (description (string-utf8 300))
)
    (let
        (
            (sender tx-sender)
            (user-info (unwrap! (get-user sender) err-not-registered))
            (standard-id (+ (var-get standard-nonce) u1))
        )
        (asserts! (is-eq (get role user-info) role-admin) err-not-authorized)

        (map-set standards standard-id {
            standard-name: standard-name,
            description: description,
            enforced: true,
            created-at: stacks-block-height
        })

        (var-set standard-nonce standard-id)
        (ok standard-id)
    )
)

;; Update standard enforcement status
(define-public (toggle-standard (standard-id uint) (enforced bool))
    (let
        (
            (sender tx-sender)
            (user-info (unwrap! (get-user sender) err-not-registered))
            (standard (unwrap! (get-standard standard-id) err-proposal-not-found))
        )
        (asserts! (is-eq (get role user-info) role-admin) err-not-authorized)

        (ok (map-set standards standard-id
            (merge standard { enforced: enforced })
        ))
    )
)

;; Update voting parameters (admin only)
(define-public (set-voting-period (new-period uint))
    (let
        (
            (sender tx-sender)
            (user-info (unwrap! (get-user sender) err-not-registered))
        )
        (asserts! (is-eq (get role user-info) role-admin) err-not-authorized)
        (var-set min-voting-period new-period)
        (ok true)
    )
)

(define-public (set-quorum-percentage (new-quorum uint))
    (let
        (
            (sender tx-sender)
            (user-info (unwrap! (get-user sender) err-not-registered))
        )
        (asserts! (is-eq (get role user-info) role-admin) err-not-authorized)
        (asserts! (<= new-quorum u100) err-invalid-status)
        (var-set quorum-percentage new-quorum)
        (ok true)
    )
)

;; Initialize contract with owner as admin
(map-set users contract-owner {
    role: role-admin,
    registered-at: stacks-block-height,
    active: true
})

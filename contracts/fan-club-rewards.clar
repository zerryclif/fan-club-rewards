;; Fan Club Rewards System
;; A blockchain-based loyalty platform for rewarding fan engagement

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-already-registered (err u101))
(define-constant err-not-registered (err u102))
(define-constant err-invalid-engagement-type (err u103))
(define-constant err-insufficient-points (err u104))
(define-constant err-reward-not-found (err u105))
(define-constant err-reward-unavailable (err u106))
(define-constant err-invalid-amount (err u107))
(define-constant err-contract-paused (err u108))
(define-constant err-invalid-tier (err u109))
(define-constant err-engagement-not-found (err u110))

;; Tier thresholds
(define-constant tier-bronze u0)
(define-constant tier-silver u1000)
(define-constant tier-gold u5000)
(define-constant tier-platinum u15000)
(define-constant tier-diamond u50000)

;; Engagement types
(define-constant engagement-social-media u1)
(define-constant engagement-event-attendance u2)
(define-constant engagement-content-creation u3)
(define-constant engagement-merchandise-purchase u4)
(define-constant engagement-referral u5)
(define-constant engagement-community-contribution u6)

;; Data Variables
(define-data-var contract-paused bool false)
(define-data-var total-members uint u0)
(define-data-var total-engagements uint u0)
(define-data-var total-rewards-created uint u0)
(define-data-var total-claims uint u0)
(define-data-var total-points-distributed uint u0)

;; Data Maps

;; Member information storage
(define-map members
  principal
  {
    points: uint,
    tier: uint,
    total-engagements: uint,
    join-block: uint,
    last-activity-block: uint,
    total-claimed-rewards: uint,
    is-active: bool
  }
)

;; Engagement records
(define-map engagements
  uint
  {
    member: principal,
    engagement-type: uint,
    points-earned: uint,
    timestamp: uint,
    description: (string-ascii 256)
  }
)

;; Reward catalog
(define-map rewards
  uint
  {
    name: (string-ascii 100),
    description: (string-ascii 256),
    points-required: uint,
    total-available: uint,
    total-claimed: uint,
    is-active: bool,
    tier-required: uint
  }
)

;; Member claim history
(define-map member-claims
  { member: principal, claim-id: uint }
  {
    reward-id: uint,
    points-spent: uint,
    claim-block: uint
  }
)

;; Member claim counter
(define-map member-claim-count
  principal
  uint
)

;; Engagement type point values
(define-map engagement-point-values
  uint
  uint
)

;; Read-only functions

(define-read-only (get-member-info (member principal))
  (ok (map-get? members member))
)

(define-read-only (get-engagement-info (engagement-id uint))
  (ok (map-get? engagements engagement-id))
)

(define-read-only (get-reward-info (reward-id uint))
  (ok (map-get? rewards reward-id))
)

(define-read-only (get-member-claim (member principal) (claim-id uint))
  (ok (map-get? member-claims { member: member, claim-id: claim-id }))
)

(define-read-only (get-total-members)
  (ok (var-get total-members))
)

(define-read-only (get-total-engagements)
  (ok (var-get total-engagements))
)

(define-read-only (get-total-rewards-created)
  (ok (var-get total-rewards-created))
)

(define-read-only (get-total-claims)
  (ok (var-get total-claims))
)

(define-read-only (get-contract-paused)
  (ok (var-get contract-paused))
)

(define-read-only (get-member-tier (points uint))
  (ok
    (if (>= points tier-diamond)
      u5
      (if (>= points tier-platinum)
        u4
        (if (>= points tier-gold)
          u3
          (if (>= points tier-silver)
            u2
            u1
          )
        )
      )
    )
  )
)

(define-read-only (get-tier-name (tier uint))
  (ok
    (if (is-eq tier u5)
      "Diamond"
      (if (is-eq tier u4)
        "Platinum"
        (if (is-eq tier u3)
          "Gold"
          (if (is-eq tier u2)
            "Silver"
            "Bronze"
          )
        )
      )
    )
  )
)

(define-read-only (is-member-registered (member principal))
  (ok (is-some (map-get? members member)))
)

(define-read-only (get-member-claim-count (member principal))
  (ok (default-to u0 (map-get? member-claim-count member)))
)

(define-read-only (get-engagement-point-value (engagement-type uint))
  (ok (default-to u0 (map-get? engagement-point-values engagement-type)))
)

(define-read-only (get-total-points-distributed)
  (ok (var-get total-points-distributed))
)

;; Private functions

(define-private (calculate-tier (points uint))
  (if (>= points tier-diamond)
    u5
    (if (>= points tier-platinum)
      u4
      (if (>= points tier-gold)
        u3
        (if (>= points tier-silver)
          u2
          u1
        )
      )
    )
  )
)

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

;; Public functions

;; Member registration
(define-public (register-member)
  (let
    (
      (member tx-sender)
      (existing-member (map-get? members member))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (is-none existing-member) err-already-registered)
    (map-set members member {
      points: u0,
      tier: u1,
      total-engagements: u0,
      join-block: stacks-block-height,
      last-activity-block: stacks-block-height,
      total-claimed-rewards: u0,
      is-active: true
    })
    (var-set total-members (+ (var-get total-members) u1))
    (ok true)
  )
)

;; Log engagement activity
(define-public (log-engagement (engagement-type uint) (points uint))
  (let
    (
      (member tx-sender)
      (member-data (unwrap! (map-get? members member) err-not-registered))
      (new-points (+ (get points member-data) points))
      (new-tier (calculate-tier new-points))
      (engagement-id (+ (var-get total-engagements) u1))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (> points u0) err-invalid-amount)
    (asserts! (and (>= engagement-type u1) (<= engagement-type u6)) err-invalid-engagement-type)
    (map-set members member (merge member-data {
      points: new-points,
      tier: new-tier,
      total-engagements: (+ (get total-engagements member-data) u1),
      last-activity-block: stacks-block-height
    }))
    (map-set engagements engagement-id {
      member: member,
      engagement-type: engagement-type,
      points-earned: points,
      timestamp: stacks-block-height,
      description: ""
    })
    (var-set total-engagements engagement-id)
    (var-set total-points-distributed (+ (var-get total-points-distributed) points))
    (ok engagement-id)
  )
)

;; Create reward in catalog
(define-public (create-reward (name (string-ascii 100)) (description (string-ascii 256)) (points-required uint) (available uint) (tier-required uint))
  (let
    (
      (reward-id (+ (var-get total-rewards-created) u1))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (> points-required u0) err-invalid-amount)
    (asserts! (> available u0) err-invalid-amount)
    (asserts! (and (>= tier-required u1) (<= tier-required u5)) err-invalid-tier)
    (map-set rewards reward-id {
      name: name,
      description: description,
      points-required: points-required,
      total-available: available,
      total-claimed: u0,
      is-active: true,
      tier-required: tier-required
    })
    (var-set total-rewards-created reward-id)
    (ok reward-id)
  )
)

;; Claim reward
(define-public (claim-reward (reward-id uint))
  (let
    (
      (member tx-sender)
      (member-data (unwrap! (map-get? members member) err-not-registered))
      (reward-data (unwrap! (map-get? rewards reward-id) err-reward-not-found))
      (member-points (get points member-data))
      (member-tier (get tier member-data))
      (reward-points (get points-required reward-data))
      (reward-tier (get tier-required reward-data))
      (available (- (get total-available reward-data) (get total-claimed reward-data)))
      (claim-count (default-to u0 (map-get? member-claim-count member)))
      (new-claim-id (+ claim-count u1))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (get is-active reward-data) err-reward-unavailable)
    (asserts! (>= member-points reward-points) err-insufficient-points)
    (asserts! (>= member-tier reward-tier) err-insufficient-points)
    (asserts! (> available u0) err-reward-unavailable)
    (map-set members member (merge member-data {
      points: (- member-points reward-points),
      total-claimed-rewards: (+ (get total-claimed-rewards member-data) u1),
      last-activity-block: stacks-block-height
    }))
    (map-set rewards reward-id (merge reward-data {
      total-claimed: (+ (get total-claimed reward-data) u1)
    }))
    (map-set member-claims { member: member, claim-id: new-claim-id } {
      reward-id: reward-id,
      points-spent: reward-points,
      claim-block: stacks-block-height
    })
    (map-set member-claim-count member new-claim-id)
    (var-set total-claims (+ (var-get total-claims) u1))
    (ok new-claim-id)
  )
)

;; Admin: Adjust member points
(define-public (adjust-member-points (member principal) (points uint) (add bool))
  (let
    (
      (member-data (unwrap! (map-get? members member) err-not-registered))
      (current-points (get points member-data))
      (new-points (if add (+ current-points points) (if (>= current-points points) (- current-points points) u0)))
      (new-tier (calculate-tier new-points))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> points u0) err-invalid-amount)
    (map-set members member (merge member-data {
      points: new-points,
      tier: new-tier
    }))
    (ok new-points)
  )
)

;; Admin: Update reward availability
(define-public (update-reward-availability (reward-id uint) (new-available uint))
  (let
    (
      (reward-data (unwrap! (map-get? rewards reward-id) err-reward-not-found))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (map-set rewards reward-id (merge reward-data {
      total-available: new-available
    }))
    (ok true)
  )
)

;; Admin: Toggle reward active status
(define-public (toggle-reward-status (reward-id uint))
  (let
    (
      (reward-data (unwrap! (map-get? rewards reward-id) err-reward-not-found))
      (current-status (get is-active reward-data))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (map-set rewards reward-id (merge reward-data {
      is-active: (not current-status)
    }))
    (ok (not current-status))
  )
)

;; Admin: Set engagement point value
(define-public (set-engagement-point-value (engagement-type uint) (points uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (and (>= engagement-type u1) (<= engagement-type u6)) err-invalid-engagement-type)
    (asserts! (> points u0) err-invalid-amount)
    (map-set engagement-point-values engagement-type points)
    (ok true)
  )
)

;; Admin: Toggle member active status
(define-public (toggle-member-status (member principal))
  (let
    (
      (member-data (unwrap! (map-get? members member) err-not-registered))
      (current-status (get is-active member-data))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (map-set members member (merge member-data {
      is-active: (not current-status)
    }))
    (ok (not current-status))
  )
)

;; Admin: Pause contract
(define-public (pause-contract)
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (var-set contract-paused true)
    (ok true)
  )
)

;; Admin: Unpause contract
(define-public (unpause-contract)
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (var-set contract-paused false)
    (ok true)
  )
)

;; Batch log multiple engagements
(define-public (batch-log-engagements (engagement-type uint) (points-per-engagement uint) (count uint))
  (let
    (
      (member tx-sender)
      (member-data (unwrap! (map-get? members member) err-not-registered))
      (total-points (* points-per-engagement count))
      (new-points (+ (get points member-data) total-points))
      (new-tier (calculate-tier new-points))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (> points-per-engagement u0) err-invalid-amount)
    (asserts! (> count u0) err-invalid-amount)
    (asserts! (and (>= engagement-type u1) (<= engagement-type u6)) err-invalid-engagement-type)
    (map-set members member (merge member-data {
      points: new-points,
      tier: new-tier,
      total-engagements: (+ (get total-engagements member-data) count),
      last-activity-block: stacks-block-height
    }))
    (var-set total-points-distributed (+ (var-get total-points-distributed) total-points))
    (ok total-points)
  )
)

;; Transfer points between members (admin only)
(define-public (transfer-points (from principal) (to principal) (points uint))
  (let
    (
      (from-data (unwrap! (map-get? members from) err-not-registered))
      (to-data (unwrap! (map-get? members to) err-not-registered))
      (from-points (get points from-data))
      (to-points (get points to-data))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> points u0) err-invalid-amount)
    (asserts! (>= from-points points) err-insufficient-points)
    (map-set members from (merge from-data {
      points: (- from-points points),
      tier: (calculate-tier (- from-points points))
    }))
    (map-set members to (merge to-data {
      points: (+ to-points points),
      tier: (calculate-tier (+ to-points points))
    }))
    (ok true)
  )
)

;; title: fan-club-rewards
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


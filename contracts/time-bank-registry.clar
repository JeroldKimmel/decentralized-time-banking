;; time-bank-registry.clar
;; A smart contract for time-based service exchange

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-MEMBER-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-MEMBER (err u102))
(define-constant ERR-INSUFFICIENT-CREDITS (err u103))
(define-constant ERR-SERVICE-NOT-FOUND (err u104))
(define-constant ERR-INVALID-RATING (err u105))
(define-constant ERR-EXCHANGE-NOT-FOUND (err u106))
(define-constant ERR-CANNOT-RATE-SELF (err u107))
(define-constant ERR-INVALID-AMOUNT (err u108))

;; Initial credits for new members
(define-constant INITIAL-CREDITS u5)
(define-constant MIN-RATING u1)
(define-constant MAX-RATING u5)

;; Data Variables
(define-data-var member-nonce uint u0)
(define-data-var service-nonce uint u0)
(define-data-var exchange-nonce uint u0)
(define-data-var total-exchanges uint u0)

;; Data Maps
(define-map members
  { member: principal }
  {
    name: (string-ascii 100),
    skills: (string-ascii 300),
    credit-balance: uint,
    total-rating: uint,
    rating-count: uint,
    services-provided: uint,
    services-received: uint,
    joined-at: uint,
    is-active: bool
  }
)

(define-map service-listings
  { service-id: uint }
  {
    provider: principal,
    title: (string-ascii 100),
    description: (string-ascii 300),
    category: (string-ascii 50),
    estimated-hours: uint,
    is-available: bool,
    created-at: uint
  }
)

(define-map service-exchanges
  { exchange-id: uint }
  {
    service-id: uint,
    provider: principal,
    receiver: principal,
    hours: uint,
    credits: uint,
    completed: bool,
    provider-rated: bool,
    receiver-rated: bool,
    created-at: uint,
    completed-at: uint
  }
)

(define-map member-services
  { member: principal, service-index: uint }
  { service-id: uint }
)

(define-map service-ratings
  { exchange-id: uint, rater: principal }
  {
    rating: uint,
    comment: (string-ascii 200),
    rated-at: uint
  }
)

;; Private Functions

(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (calculate-average-rating (total-rating uint) (rating-count uint))
  (if (> rating-count u0)
    (/ total-rating rating-count)
    u0
  )
)

;; Public Functions

;; Register as a member
(define-public (register-member (name (string-ascii 100)) (skills (string-ascii 300)))
  (let
    (
      (existing-member (map-get? members { member: tx-sender }))
    )
    (asserts! (is-none existing-member) ERR-ALREADY-MEMBER)
    (map-set members
      { member: tx-sender }
      {
        name: name,
        skills: skills,
        credit-balance: INITIAL-CREDITS,
        total-rating: u0,
        rating-count: u0,
        services-provided: u0,
        services-received: u0,
        joined-at: stacks-block-height,
        is-active: true
      }
    )
    (var-set member-nonce (+ (var-get member-nonce) u1))
    (ok true)
  )
)

;; List a service
(define-public (list-service (title (string-ascii 100)) (description (string-ascii 300)) (category (string-ascii 50)) (estimated-hours uint))
  (let
    (
      (new-service-id (+ (var-get service-nonce) u1))
      (member (unwrap! (map-get? members { member: tx-sender }) ERR-MEMBER-NOT-FOUND))
      (service-index (get services-provided member))
    )
    (asserts! (get is-active member) ERR-NOT-AUTHORIZED)
    (asserts! (> estimated-hours u0) ERR-INVALID-AMOUNT)
    
    (map-set service-listings
      { service-id: new-service-id }
      {
        provider: tx-sender,
        title: title,
        description: description,
        category: category,
        estimated-hours: estimated-hours,
        is-available: true,
        created-at: stacks-block-height
      }
    )
    
    (map-set member-services
      { member: tx-sender, service-index: service-index }
      { service-id: new-service-id }
    )
    
    (var-set service-nonce new-service-id)
    (ok new-service-id)
  )
)

;; Request a service
(define-public (request-service (service-id uint) (hours uint))
  (let
    (
      (new-exchange-id (+ (var-get exchange-nonce) u1))
      (service (unwrap! (map-get? service-listings { service-id: service-id }) ERR-SERVICE-NOT-FOUND))
      (receiver-profile (unwrap! (map-get? members { member: tx-sender }) ERR-MEMBER-NOT-FOUND))
      (provider-profile (unwrap! (map-get? members { member: (get provider service) }) ERR-MEMBER-NOT-FOUND))
      (credits-needed hours)
    )
    (asserts! (get is-available service) ERR-SERVICE-NOT-FOUND)
    (asserts! (>= (get credit-balance receiver-profile) credits-needed) ERR-INSUFFICIENT-CREDITS)
    (asserts! (not (is-eq tx-sender (get provider service))) ERR-CANNOT-RATE-SELF)
    (asserts! (> hours u0) ERR-INVALID-AMOUNT)
    
    (map-set service-exchanges
      { exchange-id: new-exchange-id }
      {
        service-id: service-id,
        provider: (get provider service),
        receiver: tx-sender,
        hours: hours,
        credits: credits-needed,
        completed: false,
        provider-rated: false,
        receiver-rated: false,
        created-at: stacks-block-height,
        completed-at: u0
      }
    )
    
    (var-set exchange-nonce new-exchange-id)
    (ok new-exchange-id)
  )
)

;; Complete a service exchange
(define-public (complete-service (exchange-id uint))
  (let
    (
      (exchange (unwrap! (map-get? service-exchanges { exchange-id: exchange-id }) ERR-EXCHANGE-NOT-FOUND))
      (provider-profile (unwrap! (map-get? members { member: (get provider exchange) }) ERR-MEMBER-NOT-FOUND))
      (receiver-profile (unwrap! (map-get? members { member: (get receiver exchange) }) ERR-MEMBER-NOT-FOUND))
      (credits (get credits exchange))
    )
    (asserts! (or (is-eq tx-sender (get provider exchange)) (is-eq tx-sender (get receiver exchange))) ERR-NOT-AUTHORIZED)
    (asserts! (not (get completed exchange)) ERR-NOT-AUTHORIZED)
    
    ;; Transfer credits from receiver to provider
    (map-set members
      { member: (get receiver exchange) }
      (merge receiver-profile {
        credit-balance: (- (get credit-balance receiver-profile) credits),
        services-received: (+ (get services-received receiver-profile) u1)
      })
    )
    
    (map-set members
      { member: (get provider exchange) }
      (merge provider-profile {
        credit-balance: (+ (get credit-balance provider-profile) credits),
        services-provided: (+ (get services-provided provider-profile) u1)
      })
    )
    
    (map-set service-exchanges
      { exchange-id: exchange-id }
      (merge exchange {
        completed: true,
        completed-at: stacks-block-height
      })
    )
    
    (var-set total-exchanges (+ (var-get total-exchanges) u1))
    (ok true)
  )
)

;; Rate a member after service
(define-public (rate-member (exchange-id uint) (rating uint) (comment (string-ascii 200)))
  (let
    (
      (exchange (unwrap! (map-get? service-exchanges { exchange-id: exchange-id }) ERR-EXCHANGE-NOT-FOUND))
      (is-provider (is-eq tx-sender (get provider exchange)))
      (is-receiver (is-eq tx-sender (get receiver exchange)))
      (rated-member (if is-provider (get receiver exchange) (get provider exchange)))
      (rated-profile (unwrap! (map-get? members { member: rated-member }) ERR-MEMBER-NOT-FOUND))
    )
    (asserts! (or is-provider is-receiver) ERR-NOT-AUTHORIZED)
    (asserts! (get completed exchange) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= rating MIN-RATING) (<= rating MAX-RATING)) ERR-INVALID-RATING)
    
    ;; Check if already rated
    (asserts! 
      (if is-provider
        (not (get provider-rated exchange))
        (not (get receiver-rated exchange))
      )
      ERR-NOT-AUTHORIZED
    )
    
    (map-set service-ratings
      { exchange-id: exchange-id, rater: tx-sender }
      {
        rating: rating,
        comment: comment,
        rated-at: stacks-block-height
      }
    )
    
    (map-set members
      { member: rated-member }
      (merge rated-profile {
        total-rating: (+ (get total-rating rated-profile) rating),
        rating-count: (+ (get rating-count rated-profile) u1)
      })
    )
    
    (map-set service-exchanges
      { exchange-id: exchange-id }
      (merge exchange {
        provider-rated: (if is-provider true (get provider-rated exchange)),
        receiver-rated: (if is-receiver true (get receiver-rated exchange))
      })
    )
    
    (ok true)
  )
)

;; Transfer credits to another member
(define-public (transfer-credits (recipient principal) (amount uint))
  (let
    (
      (sender-profile (unwrap! (map-get? members { member: tx-sender }) ERR-MEMBER-NOT-FOUND))
      (recipient-profile (unwrap! (map-get? members { member: recipient }) ERR-MEMBER-NOT-FOUND))
    )
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (>= (get credit-balance sender-profile) amount) ERR-INSUFFICIENT-CREDITS)
    (asserts! (not (is-eq tx-sender recipient)) ERR-CANNOT-RATE-SELF)
    
    (map-set members
      { member: tx-sender }
      (merge sender-profile {
        credit-balance: (- (get credit-balance sender-profile) amount)
      })
    )
    
    (map-set members
      { member: recipient }
      (merge recipient-profile {
        credit-balance: (+ (get credit-balance recipient-profile) amount)
      })
    )
    
    (ok true)
  )
)

;; Update member profile
(define-public (update-profile (name (string-ascii 100)) (skills (string-ascii 300)))
  (let
    (
      (member (unwrap! (map-get? members { member: tx-sender }) ERR-MEMBER-NOT-FOUND))
    )
    (map-set members
      { member: tx-sender }
      (merge member { name: name, skills: skills })
    )
    (ok true)
  )
)

;; Toggle service availability
(define-public (toggle-service-availability (service-id uint))
  (let
    (
      (service (unwrap! (map-get? service-listings { service-id: service-id }) ERR-SERVICE-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get provider service)) ERR-NOT-AUTHORIZED)
    (map-set service-listings
      { service-id: service-id }
      (merge service { is-available: (not (get is-available service)) })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get member profile
(define-read-only (get-member-profile (member principal))
  (ok (map-get? members { member: member }))
)

;; Get credit balance
(define-read-only (get-credit-balance (member principal))
  (ok (get credit-balance (default-to
    { name: "", skills: "", credit-balance: u0, total-rating: u0, rating-count: u0, 
      services-provided: u0, services-received: u0, joined-at: u0, is-active: false }
    (map-get? members { member: member }))))
)

;; Get member rating
(define-read-only (get-member-rating (member principal))
  (let
    (
      (profile (unwrap! (map-get? members { member: member }) ERR-MEMBER-NOT-FOUND))
    )
    (ok {
      average-rating: (calculate-average-rating (get total-rating profile) (get rating-count profile)),
      total-ratings: (get rating-count profile)
    })
  )
)

;; Get service listing
(define-read-only (get-service (service-id uint))
  (ok (map-get? service-listings { service-id: service-id }))
)

;; Get service exchange
(define-read-only (get-exchange (exchange-id uint))
  (ok (map-get? service-exchanges { exchange-id: exchange-id }))
)

;; Get rating for an exchange
(define-read-only (get-rating (exchange-id uint) (rater principal))
  (ok (map-get? service-ratings { exchange-id: exchange-id, rater: rater }))
)

;; Get member's service by index
(define-read-only (get-member-service (member principal) (service-index uint))
  (let
    (
      (service-link (map-get? member-services { member: member, service-index: service-index }))
    )
    (match service-link
      link (ok (map-get? service-listings { service-id: (get service-id link) }))
      (ok none)
    )
  )
)

;; Get total members
(define-read-only (get-total-members)
  (ok (var-get member-nonce))
)

;; Get total services
(define-read-only (get-total-services)
  (ok (var-get service-nonce))
)

;; Get total exchanges
(define-read-only (get-total-exchanges)
  (ok (var-get total-exchanges))
)

;; Get community stats
(define-read-only (get-community-stats)
  (ok {
    total-members: (var-get member-nonce),
    total-services: (var-get service-nonce),
    total-exchanges: (var-get total-exchanges)
  })
)


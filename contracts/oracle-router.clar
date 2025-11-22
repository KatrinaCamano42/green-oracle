;; title: oracle-router
;; version: 1.0.0
;; summary: Routing and orchestration contract for oracle interactions
;; description: Manages data requests, oracle provider registration, and response validation

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-fee (err u103))
(define-constant err-invalid-provider (err u104))
(define-constant err-request-fulfilled (err u105))
(define-constant err-request-expired (err u106))
(define-constant err-invalid-status (err u107))
(define-constant err-unauthorized (err u108))

(define-constant min-request-fee u1000000) ;; 1 STX minimum
(define-constant request-expiry-blocks u144) ;; ~24 hours

;; data vars
(define-data-var request-nonce uint u0)
(define-data-var total-requests uint u0)
(define-data-var total-fulfilled uint u0)
(define-data-var platform-fee-percent uint u5) ;; 5% platform fee

;; data maps
(define-map oracle-providers
  principal
  {
    active: bool,
    total-fulfilled: uint,
    reputation-score: uint,
    registered-at: uint
  }
)

(define-map data-requests
  uint
  {
    requester: principal,
    provider: (optional principal),
    data-source: (string-ascii 256),
    callback-contract: (optional principal),
    fee: uint,
    status: (string-ascii 20),
    created-at: uint,
    fulfilled-at: (optional uint)
  }
)

(define-map request-responses
  uint
  {
    data-value: (string-utf8 1024),
    timestamp: uint,
    provider: principal
  }
)

(define-map provider-earnings
  principal
  uint
)

;; public functions

;; Register as an oracle provider
(define-public (register-provider)
  (let
    (
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? oracle-providers caller)) err-already-exists)
    (map-set oracle-providers caller {
      active: true,
      total-fulfilled: u0,
      reputation-score: u100,
      registered-at: stacks-block-height
    })
    (ok true)
  )
)

;; Deactivate provider status
(define-public (deactivate-provider)
  (let
    (
      (caller tx-sender)
      (provider-data (unwrap! (map-get? oracle-providers caller) err-not-found))
    )
    (map-set oracle-providers caller (merge provider-data { active: false }))
    (ok true)
  )
)

;; Create a new data request
(define-public (create-request (data-source (string-ascii 256)) (fee uint))
  (let
    (
      (request-id (var-get request-nonce))
      (caller tx-sender)
    )
    (asserts! (>= fee min-request-fee) err-insufficient-fee)
    (try! (stx-transfer? fee caller (as-contract tx-sender)))
    
    (map-set data-requests request-id {
      requester: caller,
      provider: none,
      data-source: data-source,
      callback-contract: none,
      fee: fee,
      status: "pending",
      created-at: stacks-block-height,
      fulfilled-at: none
    })
    
    (var-set request-nonce (+ request-id u1))
    (var-set total-requests (+ (var-get total-requests) u1))
    (ok request-id)
  )
)

;; Fulfill a data request (providers only)
(define-public (fulfill-request (request-id uint) (data-value (string-utf8 1024)))
  (let
    (
      (caller tx-sender)
      (request (unwrap! (map-get? data-requests request-id) err-not-found))
      (provider-data (unwrap! (map-get? oracle-providers caller) err-invalid-provider))
      (request-age (- stacks-block-height (get created-at request)))
      (fee (get fee request))
      (platform-fee (/ (* fee (var-get platform-fee-percent)) u100))
      (provider-payment (- fee platform-fee))
    )
    (asserts! (get active provider-data) err-invalid-provider)
    (asserts! (is-eq (get status request) "pending") err-request-fulfilled)
    (asserts! (<= request-age request-expiry-blocks) err-request-expired)
    
    ;; Update request status
    (map-set data-requests request-id (merge request {
      provider: (some caller),
      status: "fulfilled",
      fulfilled-at: (some stacks-block-height)
    }))
    
    ;; Store response data
    (map-set request-responses request-id {
      data-value: data-value,
      timestamp: stacks-block-height,
      provider: caller
    })
    
    ;; Update provider stats
    (map-set oracle-providers caller (merge provider-data {
      total-fulfilled: (+ (get total-fulfilled provider-data) u1),
      reputation-score: (+ (get reputation-score provider-data) u10)
    }))
    
    ;; Track provider earnings
    (map-set provider-earnings caller 
      (+ (default-to u0 (map-get? provider-earnings caller)) provider-payment)
    )
    
    ;; Pay the provider
    (try! (as-contract (stx-transfer? provider-payment tx-sender caller)))
    
    (var-set total-fulfilled (+ (var-get total-fulfilled) u1))
    (ok true)
  )
)

;; Withdraw accumulated earnings
(define-public (withdraw-earnings)
  (let
    (
      (caller tx-sender)
      (earnings (default-to u0 (map-get? provider-earnings caller)))
    )
    (asserts! (> earnings u0) err-not-found)
    (map-delete provider-earnings caller)
    (ok earnings)
  )
)

;; Cancel a pending request (requester only)
(define-public (cancel-request (request-id uint))
  (let
    (
      (caller tx-sender)
      (request (unwrap! (map-get? data-requests request-id) err-not-found))
    )
    (asserts! (is-eq caller (get requester request)) err-unauthorized)
    (asserts! (is-eq (get status request) "pending") err-invalid-status)
    
    (map-set data-requests request-id (merge request { status: "cancelled" }))
    
    ;; Refund the fee
    (try! (as-contract (stx-transfer? (get fee request) tx-sender caller)))
    (ok true)
  )
)

;; Update platform fee (owner only)
(define-public (set-platform-fee (new-fee-percent uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee-percent u20) err-invalid-status) ;; Max 20%
    (var-set platform-fee-percent new-fee-percent)
    (ok true)
  )
)

;; read only functions

;; Get request details
(define-read-only (get-request (request-id uint))
  (map-get? data-requests request-id)
)

;; Get response data
(define-read-only (get-response (request-id uint))
  (map-get? request-responses request-id)
)

;; Get provider info
(define-read-only (get-provider-info (provider principal))
  (map-get? oracle-providers provider)
)

;; Get provider earnings
(define-read-only (get-provider-earnings (provider principal))
  (ok (default-to u0 (map-get? provider-earnings provider)))
)

;; Get platform stats
(define-read-only (get-platform-stats)
  (ok {
    total-requests: (var-get total-requests),
    total-fulfilled: (var-get total-fulfilled),
    platform-fee-percent: (var-get platform-fee-percent),
    min-request-fee: min-request-fee
  })
)

;; Check if provider is active
(define-read-only (is-active-provider (provider principal))
  (match (map-get? oracle-providers provider)
    provider-data (ok (get active provider-data))
    (ok false)
  )
)

;; Get request count
(define-read-only (get-request-count)
  (ok (var-get request-nonce))
)



;; title: invention-disclosure
;; version: 1.0.0
;; summary: IP registry smart contract for invention disclosure documentation and prior art establishment
;; description: This contract allows inventors to register inventions, establish prior art, and maintain a decentralized IP registry on the Stacks blockchain

;; constants
(define-constant ERR-NOT-AUTHORIZED (err u401))
(define-constant ERR-INVALID-INPUT (err u400))
(define-constant ERR-ALREADY-EXISTS (err u409))
(define-constant ERR-NOT-FOUND (err u404))
(define-constant ERR-INSUFFICIENT-FUNDS (err u402))

(define-constant CONTRACT-OWNER tx-sender)
(define-constant REGISTRATION-FEE u1000000) ;; 1 STX in microSTX

;; data vars
(define-data-var next-invention-id uint u1)
(define-data-var contract-enabled bool true)

;; data maps
(define-map inventions
    uint
    {
        title: (string-ascii 100),
        description: (string-ascii 1000),
        inventor: principal,
        block-height: uint,
        ipfs-hash: (optional (string-ascii 64)),
        category: (string-ascii 50),
        is-public: bool
    }
)

(define-map inventor-inventions
    principal
    (list 100 uint)
)

(define-map prior-art
    uint
    {
        invention-id: uint,
        submitter: principal,
        description: (string-ascii 500),
        evidence-hash: (optional (string-ascii 64)),
        block-height: uint,
        verified: bool
    }
)

(define-map invention-prior-art
    uint
    (list 50 uint)
)

(define-map next-prior-art-id-var
    bool
    uint
)

;; Initialize prior art counter
(map-set next-prior-art-id-var true u1)

;; public functions

;; Register a new invention disclosure
(define-public (register-invention
    (title (string-ascii 100))
    (description (string-ascii 1000))
    (ipfs-hash (optional (string-ascii 64)))
    (category (string-ascii 50))
    (is-public bool))
    (let
        (
            (invention-id (var-get next-invention-id))
            (current-inventions (default-to (list) (map-get? inventor-inventions tx-sender)))
        )
        (asserts! (var-get contract-enabled) ERR-NOT-AUTHORIZED)
        (asserts! (> (len title) u0) ERR-INVALID-INPUT)
        (asserts! (> (len description) u0) ERR-INVALID-INPUT)
        (asserts! (> (len category) u0) ERR-INVALID-INPUT)

        ;; Check if fee payment is successful
        (try! (stx-transfer? REGISTRATION-FEE tx-sender CONTRACT-OWNER))

        ;; Store invention data
        (map-set inventions invention-id {
            title: title,
            description: description,
            inventor: tx-sender,
            block-height: block-height,
            ipfs-hash: ipfs-hash,
            category: category,
            is-public: is-public
        })

        ;; Update inventor's invention list
        (map-set inventor-inventions tx-sender (unwrap! (as-max-len? (append current-inventions invention-id) u100) ERR-INVALID-INPUT))

        ;; Increment next invention ID
        (var-set next-invention-id (+ invention-id u1))

        (ok invention-id)
    )
)

;; Submit prior art for an invention
(define-public (submit-prior-art
    (invention-id uint)
    (description (string-ascii 500))
    (evidence-hash (optional (string-ascii 64))))
    (let
        (
            (prior-art-id (default-to u1 (map-get? next-prior-art-id-var true)))
            (current-prior-art (default-to (list) (map-get? invention-prior-art invention-id)))
        )
        (asserts! (var-get contract-enabled) ERR-NOT-AUTHORIZED)
        (asserts! (is-some (map-get? inventions invention-id)) ERR-NOT-FOUND)
        (asserts! (> (len description) u0) ERR-INVALID-INPUT)

        ;; Store prior art data
        (map-set prior-art prior-art-id {
            invention-id: invention-id,
            submitter: tx-sender,
            description: description,
            evidence-hash: evidence-hash,
            block-height: block-height,
            verified: false
        })

        ;; Update invention's prior art list
        (map-set invention-prior-art invention-id (unwrap! (as-max-len? (append current-prior-art prior-art-id) u50) ERR-INVALID-INPUT))

        ;; Increment next prior art ID
        (map-set next-prior-art-id-var true (+ prior-art-id u1))

        (ok prior-art-id)
    )
)

;; Verify prior art (only contract owner can verify)
(define-public (verify-prior-art (prior-art-id uint))
    (let
        (
            (prior-art-data (unwrap! (map-get? prior-art prior-art-id) ERR-NOT-FOUND))
        )
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (var-get contract-enabled) ERR-NOT-AUTHORIZED)

        (map-set prior-art prior-art-id (merge prior-art-data {verified: true}))
        (ok true)
    )
)

;; Update invention visibility
(define-public (update-invention-visibility (invention-id uint) (is-public bool))
    (let
        (
            (invention-data (unwrap! (map-get? inventions invention-id) ERR-NOT-FOUND))
        )
        (asserts! (is-eq tx-sender (get inventor invention-data)) ERR-NOT-AUTHORIZED)
        (asserts! (var-get contract-enabled) ERR-NOT-AUTHORIZED)

        (map-set inventions invention-id (merge invention-data {is-public: is-public}))
        (ok true)
    )
)

;; Emergency functions (only contract owner)
(define-public (toggle-contract (enabled bool))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (var-set contract-enabled enabled)
        (ok enabled)
    )
)

;; read only functions

;; Get invention details
(define-read-only (get-invention (invention-id uint))
    (map-get? inventions invention-id)
)

;; Get inventions by inventor
(define-read-only (get-inventions-by-inventor (inventor principal))
    (map-get? inventor-inventions inventor)
)

;; Get prior art details
(define-read-only (get-prior-art (prior-art-id uint))
    (map-get? prior-art prior-art-id)
)

;; Get prior art for an invention
(define-read-only (get-invention-prior-art (invention-id uint))
    (map-get? invention-prior-art invention-id)
)

;; Get current invention ID counter
(define-read-only (get-next-invention-id)
    (var-get next-invention-id)
)

;; Get current prior art ID counter
(define-read-only (get-next-prior-art-id)
    (default-to u1 (map-get? next-prior-art-id-var true))
)

;; Check if contract is enabled
(define-read-only (is-contract-enabled)
    (var-get contract-enabled)
)

;; Get contract owner
(define-read-only (get-contract-owner)
    CONTRACT-OWNER
)

;; Get registration fee
(define-read-only (get-registration-fee)
    REGISTRATION-FEE
)

;; Check if invention is public or owned by caller
(define-read-only (can-view-invention (invention-id uint) (viewer principal))
    (match (map-get? inventions invention-id)
        invention-data
            (or
                (get is-public invention-data)
                (is-eq viewer (get inventor invention-data))
                (is-eq viewer CONTRACT-OWNER)
            )
        false
    )
)

;; Get public inventions count
(define-read-only (get-public-inventions-count)
    (fold count-public-inventions (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) u0)
)

;; private functions

;; Helper function to count public inventions (simplified version)
(define-private (count-public-inventions (invention-id uint) (count uint))
    (match (map-get? inventions invention-id)
        invention-data
            (if (get is-public invention-data)
                (+ count u1)
                count)
        count
    )
)

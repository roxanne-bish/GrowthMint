;; title: GrowthMint
;; version: 1.0.0
;; summary: Food innovation protocol minting synthetic tokens tracking food tech breakthroughs
;; description: A protocol for tracking and tokenizing innovations in vertical farming,
;;              lab-grown meat, cellular agriculture, and food tech breakthroughs

;; traits
;;

;; token definitions
(define-fungible-token growth-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-category (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-not-found (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-invalid-amount (err u106))

;; Innovation categories
(define-constant category-vertical-farming u1)
(define-constant category-lab-grown-meat u2)
(define-constant category-cellular-agriculture u3)
(define-constant category-food-tech u4)

;; data vars
(define-data-var total-innovations uint u0)
(define-data-var token-mint-enabled bool true)

;; data maps
;; Track innovations with their details
(define-map innovations
    { innovation-id: uint }
    {
        creator: principal,
        category: uint,
        description: (string-ascii 256),
        tokens-minted: uint,
        timestamp: uint,
        verified: bool
    }
)

;; Track token balances per innovation category
(define-map category-tokens
    { owner: principal, category: uint }
    { balance: uint }
)

;; Track authorized verifiers who can verify innovations
(define-map authorized-verifiers principal bool)

;; Track user's innovation count
(define-map user-innovations principal uint)

;; public functions

;; Initialize contract - set contract owner as first verifier
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-verifiers contract-owner true))
    )
)

;; Register a new food tech innovation
(define-public (register-innovation (category uint) (description (string-ascii 256)) (token-amount uint))
    (let
        (
            (innovation-id (+ (var-get total-innovations) u1))
            (current-user-count (default-to u0 (map-get? user-innovations tx-sender)))
        )
        (asserts! (var-get token-mint-enabled) err-not-authorized)
        (asserts! (> token-amount u0) err-invalid-amount)
        (asserts! (is-valid-category category) err-invalid-category)

        ;; Store innovation details
        (map-set innovations
            { innovation-id: innovation-id }
            {
                creator: tx-sender,
                category: category,
                description: description,
                tokens-minted: token-amount,
                timestamp: stacks-block-height,
                verified: false
            }
        )

        ;; Update counters
        (var-set total-innovations innovation-id)
        (map-set user-innovations tx-sender (+ current-user-count u1))

        ;; Mint tokens to creator
        (try! (ft-mint? growth-token token-amount tx-sender))

        ;; Track category-specific tokens
        (update-category-balance tx-sender category token-amount)

        (ok innovation-id)
    )
)

;; Verify an innovation (only authorized verifiers)
(define-public (verify-innovation (innovation-id uint))
    (let
        (
            (innovation (unwrap! (map-get? innovations { innovation-id: innovation-id }) err-not-found))
        )
        (asserts! (is-authorized-verifier tx-sender) err-not-authorized)
        (asserts! (not (get verified innovation)) err-already-exists)

        ;; Update innovation status
        (map-set innovations
            { innovation-id: innovation-id }
            (merge innovation { verified: true })
        )

        ;; Bonus tokens for verified innovations (20% bonus)
        (let
            (
                (bonus-amount (/ (* (get tokens-minted innovation) u20) u100))
                (creator (get creator innovation))
                (category (get category innovation))
            )
            (try! (ft-mint? growth-token bonus-amount creator))
            (update-category-balance creator category bonus-amount)
            (ok true)
        )
    )
)

;; Transfer tokens between users
(define-public (transfer (amount uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-authorized)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-transfer? growth-token amount sender recipient))
        (ok true)
    )
)

;; Add authorized verifier (owner only)
(define-public (add-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-verifiers verifier true))
    )
)

;; Remove authorized verifier (owner only)
(define-public (remove-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete authorized-verifiers verifier))
    )
)

;; Toggle token minting (owner only)
(define-public (toggle-minting (enabled bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (var-set token-mint-enabled enabled))
    )
)

;; Burn tokens
(define-public (burn (amount uint))
    (begin
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-burn? growth-token amount tx-sender))
        (ok true)
    )
)

;; read only functions

;; Get innovation details
(define-read-only (get-innovation (innovation-id uint))
    (map-get? innovations { innovation-id: innovation-id })
)

;; Get user's total token balance
(define-read-only (get-balance (account principal))
    (ok (ft-get-balance growth-token account))
)

;; Get user's balance for specific category
(define-read-only (get-category-balance (account principal) (category uint))
    (ok (default-to u0 (get balance (map-get? category-tokens { owner: account, category: category }))))
)

;; Get total supply
(define-read-only (get-total-supply)
    (ok (ft-get-supply growth-token))
)

;; Get total innovations count
(define-read-only (get-total-innovations)
    (ok (var-get total-innovations))
)

;; Get user's innovation count
(define-read-only (get-user-innovation-count (user principal))
    (ok (default-to u0 (map-get? user-innovations user)))
)

;; Check if address is authorized verifier
(define-read-only (is-authorized-verifier (verifier principal))
    (default-to false (map-get? authorized-verifiers verifier))
)

;; Check if minting is enabled
(define-read-only (is-minting-enabled)
    (ok (var-get token-mint-enabled))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; Get category name
(define-read-only (get-category-name (category uint))
    (ok (if (is-eq category category-vertical-farming)
        "Vertical Farming"
        (if (is-eq category category-lab-grown-meat)
            "Lab-Grown Meat"
            (if (is-eq category category-cellular-agriculture)
                "Cellular Agriculture"
                (if (is-eq category category-food-tech)
                    "Food Tech"
                    "Unknown"
                )
            )
        )
    ))
)

;; private functions

;; Validate innovation category
(define-private (is-valid-category (category uint))
    (or
        (is-eq category category-vertical-farming)
        (or
            (is-eq category category-lab-grown-meat)
            (or
                (is-eq category category-cellular-agriculture)
                (is-eq category category-food-tech)
            )
        )
    )
)

;; Update category balance for a user
(define-private (update-category-balance (owner principal) (category uint) (amount uint))
    (let
        (
            (current-balance (default-to u0 (get balance (map-get? category-tokens { owner: owner, category: category }))))
        )
        (map-set category-tokens
            { owner: owner, category: category }
            { balance: (+ current-balance amount) }
        )
        true
    )
)

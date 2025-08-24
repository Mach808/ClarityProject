;; Token Contract
;; A simple fungible token implementation with minting and transfer capabilities

(define-constant CONTRACT_OWNER tx-sender)
(define-constant TOKEN_NAME "MyToken")
(define-constant TOKEN_SYMBOL "MTK")
(define-constant DECIMALS u8)

;; Data maps
(define-map balances principal uint)
(define-map allowances (tuple (owner principal) (spender principal)) uint)

;; Events
(define-data-var total-supply uint u0)

;; Error codes
(define-constant ERR_INSUFFICIENT_BALANCE (err u1001))
(define-constant ERR_INSUFFICIENT_ALLOWANCE (err u1002))
(define-constant ERR_UNAUTHORIZED (err u1003))
(define-constant ERR_ZERO_AMOUNT (err u1004))
(define-constant ERR_SELF_TRANSFER (err u1005))

;; Public functions

;; Get token name
(define-public (get-name)
  (ok TOKEN_NAME))

;; Get token symbol
(define-public (get-symbol)
  (ok TOKEN_SYMBOL))

;; Get token decimals
(define-public (get-decimals)
  (ok DECIMALS))

;; Get total supply
(define-public (get-total-supply)
  (ok (var-get total-supply)))

;; Get balance of a principal
(define-public (get-balance (owner principal))
  (ok (default-to u0 (map-get? balances owner))))

;; Get allowance for spender
(define-public (get-allowance (owner principal) (spender principal))
  (ok (default-to u0 (map-get? allowances (tuple (owner owner) (spender spender))))))

;; Transfer tokens from sender to recipient
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (> amount u0) ERR_ZERO_AMOUNT)
    (asserts! (not (is-eq sender recipient)) ERR_SELF_TRANSFER)
    (asserts! (is-eq tx-sender sender) ERR_UNAUTHORIZED)
    (let ((sender-balance (default-to u0 (map-get? balances sender))))
      (asserts! (>= sender-balance amount) ERR_INSUFFICIENT_BALANCE)
      (map-set balances sender (- sender-balance amount))
      (map-set balances recipient (+ (default-to u0 (map-get? balances recipient)) amount))
      (ok true))))

;; Approve spender to spend tokens on behalf of owner
(define-public (approve (spender principal) (amount uint))
  (begin
    (asserts! (> amount u0) ERR_ZERO_AMOUNT)
    (map-set allowances (tuple (owner tx-sender) (spender spender)) amount)
    (ok true)))

;; Transfer tokens using allowance
(define-public (transfer-from (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (> amount u0) ERR_ZERO_AMOUNT)
    (asserts! (not (is-eq sender recipient)) ERR_SELF_TRANSFER)
    (let ((sender-balance (default-to u0 (map-get? balances sender)))
          (allowance (default-to u0 (map-get? allowances (tuple (owner sender) (spender tx-sender))))))
      (asserts! (>= sender-balance amount) ERR_INSUFFICIENT_BALANCE)
      (asserts! (>= allowance amount) ERR_INSUFFICIENT_ALLOWANCE)
      (map-set balances sender (- sender-balance amount))
      (map-set balances recipient (+ (default-to u0 (map-get? balances recipient)) amount))
      (map-set allowances (tuple (owner sender) (spender tx-sender)) (- allowance amount))
      (ok true))))

;; Mint new tokens (only contract owner)
(define-public (mint (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_ZERO_AMOUNT)
    (map-set balances recipient (+ (default-to u0 (map-get? balances recipient)) amount))
    (var-set total-supply (+ (var-get total-supply) amount))
    (ok true)))

;; Burn tokens from sender
(define-public (burn (amount uint))
  (begin
    (asserts! (> amount u0) ERR_ZERO_AMOUNT)
    (let ((sender-balance (default-to u0 (map-get? balances tx-sender))))
      (asserts! (>= sender-balance amount) ERR_INSUFFICIENT_BALANCE)
      (map-set balances tx-sender (- sender-balance amount))
      (var-set total-supply (- (var-get total-supply) amount))
      (ok true))))

;; title: ChainVault
;; version: 1.0.0
;; summary: Crypto adoption oracle tracking mainstream institutional investment, digital currency integration, and blockchain infrastructure maturation
;; description: A comprehensive oracle contract that records and tracks various metrics of cryptocurrency adoption including institutional investments, digital currency integrations, and blockchain infrastructure developments

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_INVALID_DATA (err u102))
(define-constant ERR_ALREADY_EXISTS (err u103))

;; Data Variables
(define-data-var oracle-admin principal CONTRACT_OWNER)
(define-data-var total-institutional-investments uint u0)
(define-data-var total-digital-currency-integrations uint u0)
(define-data-var total-infrastructure-reports uint u0)

;; Data Maps

;; Track institutional investments
(define-map institutional-investments
    { investment-id: uint }
    {
        institution-name: (string-ascii 100),
        investment-amount: uint,
        investment-date: uint,
        asset-type: (string-ascii 50),
        reporter: principal,
        verified: bool
    }
)

;; Track digital currency integrations
(define-map digital-currency-integrations
    { integration-id: uint }
    {
        company-name: (string-ascii 100),
        integration-type: (string-ascii 50),
        currency-supported: (string-ascii 20),
        launch-date: uint,
        reporter: principal,
        verified: bool
    }
)

;; Track blockchain infrastructure maturation
(define-map infrastructure-reports
    { report-id: uint }
    {
        category: (string-ascii 50),
        metric-name: (string-ascii 100),
        metric-value: uint,
        report-date: uint,
        reporter: principal,
        verified: bool
    }
)

;; Track authorized data reporters
(define-map authorized-reporters
    { reporter: principal }
    { authorized: bool, reports-submitted: uint }
)

;; Track adoption score components
(define-map adoption-metrics
    { metric-type: (string-ascii 50) }
    { current-value: uint, last-updated: uint }
)

;; Private Functions

(define-private (is-admin (caller principal))
    (is-eq caller (var-get oracle-admin))
)

(define-private (is-authorized-reporter (reporter principal))
    (default-to false
        (get authorized (map-get? authorized-reporters { reporter: reporter }))
    )
)

;; Read-Only Functions

(define-read-only (get-oracle-admin)
    (ok (var-get oracle-admin))
)

(define-read-only (get-institutional-investment (investment-id uint))
    (ok (map-get? institutional-investments { investment-id: investment-id }))
)

(define-read-only (get-digital-currency-integration (integration-id uint))
    (ok (map-get? digital-currency-integrations { integration-id: integration-id }))
)

(define-read-only (get-infrastructure-report (report-id uint))
    (ok (map-get? infrastructure-reports { report-id: report-id }))
)

(define-read-only (get-total-institutional-investments)
    (ok (var-get total-institutional-investments))
)

(define-read-only (get-total-digital-currency-integrations)
    (ok (var-get total-digital-currency-integrations))
)

(define-read-only (get-total-infrastructure-reports)
    (ok (var-get total-infrastructure-reports))
)

(define-read-only (is-reporter-authorized (reporter principal))
    (ok (is-authorized-reporter reporter))
)

(define-read-only (get-reporter-stats (reporter principal))
    (ok (map-get? authorized-reporters { reporter: reporter }))
)

(define-read-only (get-adoption-metric (metric-type (string-ascii 50)))
    (ok (map-get? adoption-metrics { metric-type: metric-type }))
)

(define-read-only (calculate-adoption-score)
    (let
        (
            (institutional-weight u40)
            (integration-weight u35)
            (infrastructure-weight u25)
            (institutional-count (var-get total-institutional-investments))
            (integration-count (var-get total-digital-currency-integrations))
            (infrastructure-count (var-get total-infrastructure-reports))
        )
        (ok (+
            (* institutional-count institutional-weight)
            (* integration-count integration-weight)
            (* infrastructure-count infrastructure-weight)
        ))
    )
)

;; Public Functions

;; Admin functions
(define-public (set-oracle-admin (new-admin principal))
    (begin
        (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
        (var-set oracle-admin new-admin)
        (ok true)
    )
)

(define-public (authorize-reporter (reporter principal))
    (begin
        (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
        (ok (map-set authorized-reporters
            { reporter: reporter }
            { authorized: true, reports-submitted: u0 }
        ))
    )
)

(define-public (revoke-reporter (reporter principal))
    (begin
        (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
        (ok (map-set authorized-reporters
            { reporter: reporter }
            { authorized: false, reports-submitted: u0 }
        ))
    )
)

;; Data submission functions
(define-public (submit-institutional-investment
    (institution-name (string-ascii 100))
    (investment-amount uint)
    (asset-type (string-ascii 50)))
    (let
        (
            (investment-id (+ (var-get total-institutional-investments) u1))
        )
        (asserts! (or (is-admin tx-sender) (is-authorized-reporter tx-sender)) ERR_UNAUTHORIZED)
        (asserts! (> investment-amount u0) ERR_INVALID_DATA)

        (map-set institutional-investments
            { investment-id: investment-id }
            {
                institution-name: institution-name,
                investment-amount: investment-amount,
                investment-date: stacks-block-height,
                asset-type: asset-type,
                reporter: tx-sender,
                verified: (is-admin tx-sender)
            }
        )

        (var-set total-institutional-investments investment-id)

        ;; Update reporter stats
        (match (map-get? authorized-reporters { reporter: tx-sender })
            reporter-data (map-set authorized-reporters
                { reporter: tx-sender }
                { authorized: true, reports-submitted: (+ (get reports-submitted reporter-data) u1) }
            )
            true
        )

        (ok investment-id)
    )
)

(define-public (submit-digital-currency-integration
    (company-name (string-ascii 100))
    (integration-type (string-ascii 50))
    (currency-supported (string-ascii 20)))
    (let
        (
            (integration-id (+ (var-get total-digital-currency-integrations) u1))
        )
        (asserts! (or (is-admin tx-sender) (is-authorized-reporter tx-sender)) ERR_UNAUTHORIZED)

        (map-set digital-currency-integrations
            { integration-id: integration-id }
            {
                company-name: company-name,
                integration-type: integration-type,
                currency-supported: currency-supported,
                launch-date: stacks-block-height,
                reporter: tx-sender,
                verified: (is-admin tx-sender)
            }
        )

        (var-set total-digital-currency-integrations integration-id)

        ;; Update reporter stats
        (match (map-get? authorized-reporters { reporter: tx-sender })
            reporter-data (map-set authorized-reporters
                { reporter: tx-sender }
                { authorized: true, reports-submitted: (+ (get reports-submitted reporter-data) u1) }
            )
            true
        )

        (ok integration-id)
    )
)

(define-public (submit-infrastructure-report
    (category (string-ascii 50))
    (metric-name (string-ascii 100))
    (metric-value uint))
    (let
        (
            (report-id (+ (var-get total-infrastructure-reports) u1))
        )
        (asserts! (or (is-admin tx-sender) (is-authorized-reporter tx-sender)) ERR_UNAUTHORIZED)
        (asserts! (> metric-value u0) ERR_INVALID_DATA)

        (map-set infrastructure-reports
            { report-id: report-id }
            {
                category: category,
                metric-name: metric-name,
                metric-value: metric-value,
                report-date: stacks-block-height,
                reporter: tx-sender,
                verified: (is-admin tx-sender)
            }
        )

        (var-set total-infrastructure-reports report-id)

        ;; Update reporter stats
        (match (map-get? authorized-reporters { reporter: tx-sender })
            reporter-data (map-set authorized-reporters
                { reporter: tx-sender }
                { authorized: true, reports-submitted: (+ (get reports-submitted reporter-data) u1) }
            )
            true
        )

        (ok report-id)
    )
)

;; Verification functions
(define-public (verify-institutional-investment (investment-id uint))
    (let
        (
            (investment (unwrap! (map-get? institutional-investments { investment-id: investment-id }) ERR_NOT_FOUND))
        )
        (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
        (ok (map-set institutional-investments
            { investment-id: investment-id }
            (merge investment { verified: true })
        ))
    )
)

(define-public (verify-digital-currency-integration (integration-id uint))
    (let
        (
            (integration (unwrap! (map-get? digital-currency-integrations { integration-id: integration-id }) ERR_NOT_FOUND))
        )
        (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
        (ok (map-set digital-currency-integrations
            { integration-id: integration-id }
            (merge integration { verified: true })
        ))
    )
)

(define-public (verify-infrastructure-report (report-id uint))
    (let
        (
            (report (unwrap! (map-get? infrastructure-reports { report-id: report-id }) ERR_NOT_FOUND))
        )
        (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
        (ok (map-set infrastructure-reports
            { report-id: report-id }
            (merge report { verified: true })
        ))
    )
)

;; Update adoption metrics
(define-public (update-adoption-metric
    (metric-type (string-ascii 50))
    (metric-value uint))
    (begin
        (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
        (asserts! (> metric-value u0) ERR_INVALID_DATA)
        (ok (map-set adoption-metrics
            { metric-type: metric-type }
            { current-value: metric-value, last-updated: stacks-block-height }
        ))
    )
)

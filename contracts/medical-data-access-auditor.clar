;; title: medical-data-access-auditor
;; version: 1.0.0
;; summary: Immutable audit logging for medical data access
;; description: Records all access attempts with purpose verification, party identification,
;;              suspicious activity detection, and patient compensation tracking

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_NOT_FOUND (err u201))
(define-constant ERR_INVALID_PARAMS (err u202))
(define-constant ERR_DUPLICATE (err u203))

;; Access status codes
(define-constant ACCESS_GRANTED u1)
(define-constant ACCESS_DENIED u2)
(define-constant ACCESS_PENDING u3)
(define-constant ACCESS_EMERGENCY u4)

;; Party type codes
(define-constant PARTY_PROVIDER u1)
(define-constant PARTY_RESEARCHER u2)
(define-constant PARTY_INSURER u3)
(define-constant PARTY_FAMILY u4)
(define-constant PARTY_EMERGENCY u5)

;; Data Variables
(define-data-var access-log-counter uint u0)
(define-data-var alert-counter uint u0)
(define-data-var notification-enabled bool true)

;; Data Maps

;; Immutable access logs
(define-map access-logs
  { log-id: uint }
  {
    patient: principal,
    accessor: principal,
    access-timestamp: uint,
    purpose: (string-ascii 200),
    status: uint,
    party-type: uint,
    data-accessed: (string-ascii 500),
    ip-address: (string-ascii 50),
    verified: bool
  }
)

;; Patient access history
(define-map patient-access-history
  { patient: principal }
  { log-ids: (list 200 uint), total-accesses: uint }
)

;; Provider credentials and verification
(define-map provider-credentials
  { provider: principal }
  {
    verified: bool,
    credential-type: (string-ascii 100),
    verified-at: uint,
    access-count: uint
  }
)

;; Research institution credentials
(define-map research-institutions
  { institution: principal }
  {
    verified: bool,
    institution-name: (string-ascii 200),
    ethics-approval: bool,
    verified-at: uint,
    studies-count: uint
  }
)

;; Insurance company data requests
(define-map insurance-requests
  { request-id: uint }
  {
    insurer: principal,
    patient: principal,
    request-date: uint,
    claim-number: (string-ascii 100),
    approved: bool,
    reviewed-at: uint
  }
)

;; Suspicious activity alerts
(define-map security-alerts
  { alert-id: uint }
  {
    patient: principal,
    suspicious-accessor: principal,
    alert-timestamp: uint,
    alert-reason: (string-ascii 300),
    severity: uint,
    investigated: bool
  }
)

;; Patient notification tracking
(define-map notification-records
  { patient: principal, log-id: uint }
  { notified: bool, notification-timestamp: uint }
)

;; Patient compensation for data usage
(define-map compensation-tracking
  { patient: principal, accessor: principal }
  {
    total-compensation: uint,
    last-payment: uint,
    payment-count: uint,
    data-usage-count: uint
  }
)

;; Access pattern tracking for anomaly detection
(define-map access-patterns
  { patient: principal, accessor: principal }
  { access-count: uint, last-access: uint, flagged: bool }
)

;; Public Functions

;; Log data access attempt
(define-public (log-access
  (patient principal)
  (purpose (string-ascii 200))
  (status uint)
  (party-type uint)
  (data-accessed (string-ascii 500))
  (ip-address (string-ascii 50))
)
  (let
    (
      (log-id (+ (var-get access-log-counter) u1))
      (accessor tx-sender)
    )
    (asserts! (<= status ACCESS_EMERGENCY) ERR_INVALID_PARAMS)
    (asserts! (<= party-type PARTY_EMERGENCY) ERR_INVALID_PARAMS)
    
    ;; Create immutable access log
    (map-set access-logs
      { log-id: log-id }
      {
        patient: patient,
        accessor: accessor,
        access-timestamp: stacks-block-height,
        purpose: purpose,
        status: status,
        party-type: party-type,
        data-accessed: data-accessed,
        ip-address: ip-address,
        verified: false
      }
    )
    
    ;; Update patient history
    (let
      (
        (history (default-to
          { log-ids: (list), total-accesses: u0 }
          (map-get? patient-access-history { patient: patient })
        ))
      )
      (map-set patient-access-history
        { patient: patient }
        {
          log-ids: (unwrap-panic (as-max-len? (append (get log-ids history) log-id) u200)),
          total-accesses: (+ (get total-accesses history) u1)
        }
      )
    )
    
    ;; Update access patterns
    (update-access-pattern patient accessor)
    
    ;; Trigger notification
    (map-set notification-records
      { patient: patient, log-id: log-id }
      { notified: false, notification-timestamp: u0 }
    )
    
    (var-set access-log-counter log-id)
    (ok log-id)
  )
)

;; Verify access log (admin only)
(define-public (verify-access-log (log-id uint))
  (let ((log (unwrap! (map-get? access-logs { log-id: log-id }) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (map-set access-logs
      { log-id: log-id }
      (merge log { verified: true })
    )
    (ok true)
  )
)

;; Register provider credentials
(define-public (register-provider-credential (provider principal) (credential-type (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (map-set provider-credentials
      { provider: provider }
      {
        verified: true,
        credential-type: credential-type,
        verified-at: stacks-block-height,
        access-count: u0
      }
    )
    (ok true)
  )
)

;; Register research institution
(define-public (register-research-institution (institution principal) (name (string-ascii 200)) (ethics-approved bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (map-set research-institutions
      { institution: institution }
      {
        verified: true,
        institution-name: name,
        ethics-approval: ethics-approved,
        verified-at: stacks-block-height,
        studies-count: u0
      }
    )
    (ok true)
  )
)

;; Submit insurance data request
(define-public (submit-insurance-request (patient principal) (claim-number (string-ascii 100)))
  (let
    ((request-id (+ (var-get access-log-counter) u1)))
    (map-set insurance-requests
      { request-id: request-id }
      {
        insurer: tx-sender,
        patient: patient,
        request-date: stacks-block-height,
        claim-number: claim-number,
        approved: false,
        reviewed-at: u0
      }
    )
    (ok request-id)
  )
)

;; Approve insurance request (patient only)
(define-public (approve-insurance-request (request-id uint))
  (let ((request (unwrap! (map-get? insurance-requests { request-id: request-id }) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get patient request)) ERR_UNAUTHORIZED)
    (map-set insurance-requests
      { request-id: request-id }
      (merge request { approved: true, reviewed-at: stacks-block-height })
    )
    (ok true)
  )
)

;; Flag suspicious activity
(define-public (flag-suspicious-activity
  (patient principal)
  (suspicious-accessor principal)
  (reason (string-ascii 300))
  (severity uint)
)
  (let ((alert-id (+ (var-get alert-counter) u1)))
    (map-set security-alerts
      { alert-id: alert-id }
      {
        patient: patient,
        suspicious-accessor: suspicious-accessor,
        alert-timestamp: stacks-block-height,
        alert-reason: reason,
        severity: severity,
        investigated: false
      }
    )
    
    ;; Flag access pattern
    (match (map-get? access-patterns { patient: patient, accessor: suspicious-accessor })
      pattern
        (map-set access-patterns
          { patient: patient, accessor: suspicious-accessor }
          (merge pattern { flagged: true })
        )
      true
    )
    
    (var-set alert-counter alert-id)
    (ok alert-id)
  )
)

;; Mark alert as investigated
(define-public (mark-alert-investigated (alert-id uint))
  (let ((alert (unwrap! (map-get? security-alerts { alert-id: alert-id }) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (map-set security-alerts
      { alert-id: alert-id }
      (merge alert { investigated: true })
    )
    (ok true)
  )
)

;; Record patient compensation
(define-public (record-compensation (patient principal) (amount uint))
  (let
    (
      (current (default-to
        { total-compensation: u0, last-payment: u0, payment-count: u0, data-usage-count: u0 }
        (map-get? compensation-tracking { patient: patient, accessor: tx-sender })
      ))
    )
    (map-set compensation-tracking
      { patient: patient, accessor: tx-sender }
      {
        total-compensation: (+ (get total-compensation current) amount),
        last-payment: stacks-block-height,
        payment-count: (+ (get payment-count current) u1),
        data-usage-count: (+ (get data-usage-count current) u1)
      }
    )
    (ok true)
  )
)

;; Mark notification as sent
(define-public (mark-notification-sent (patient principal) (log-id uint))
  (begin
    (map-set notification-records
      { patient: patient, log-id: log-id }
      { notified: true, notification-timestamp: stacks-block-height }
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get access log
(define-read-only (get-access-log (log-id uint))
  (ok (map-get? access-logs { log-id: log-id }))
)

;; Get patient access history
(define-read-only (get-patient-history (patient principal))
  (ok (map-get? patient-access-history { patient: patient }))
)

;; Get provider credentials
(define-read-only (get-provider-credentials (provider principal))
  (ok (map-get? provider-credentials { provider: provider }))
)

;; Check if provider is verified
(define-read-only (is-provider-verified (provider principal))
  (match (map-get? provider-credentials { provider: provider })
    creds (get verified creds)
    false
  )
)

;; Get research institution info
(define-read-only (get-research-institution (institution principal))
  (ok (map-get? research-institutions { institution: institution }))
)

;; Get insurance request
(define-read-only (get-insurance-request (request-id uint))
  (ok (map-get? insurance-requests { request-id: request-id }))
)

;; Get security alert
(define-read-only (get-security-alert (alert-id uint))
  (ok (map-get? security-alerts { alert-id: alert-id }))
)

;; Get compensation info
(define-read-only (get-compensation (patient principal) (accessor principal))
  (ok (map-get? compensation-tracking { patient: patient, accessor: accessor }))
)

;; Get access pattern
(define-read-only (get-access-pattern (patient principal) (accessor principal))
  (ok (map-get? access-patterns { patient: patient, accessor: accessor }))
)

;; Check if access is flagged
(define-read-only (is-access-flagged (patient principal) (accessor principal))
  (match (map-get? access-patterns { patient: patient, accessor: accessor })
    pattern (get flagged pattern)
    false
  )
)

;; Get notification status
(define-read-only (get-notification-status (patient principal) (log-id uint))
  (ok (map-get? notification-records { patient: patient, log-id: log-id }))
)

;; Get total access logs
(define-read-only (get-total-logs)
  (ok (var-get access-log-counter))
)

;; Get total alerts
(define-read-only (get-total-alerts)
  (ok (var-get alert-counter))
)

;; Private Functions

;; Update access pattern for anomaly detection
(define-private (update-access-pattern (patient principal) (accessor principal))
  (let
    (
      (pattern (default-to
        { access-count: u0, last-access: u0, flagged: false }
        (map-get? access-patterns { patient: patient, accessor: accessor })
      ))
      (new-count (+ (get access-count pattern) u1))
    )
    (map-set access-patterns
      { patient: patient, accessor: accessor }
      {
        access-count: new-count,
        last-access: stacks-block-height,
        flagged: (get flagged pattern)
      }
    )
    true
  )
)


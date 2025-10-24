;; title: healthcare-consent-registry
;; version: 1.0.0
;; summary: Manages patient consent preferences for medical data sharing
;; description: Handles consent permissions with time limits, purpose restrictions,
;;              emergency protocols, family access, and research participation

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_INVALID_PARAMS (err u102))
(define-constant ERR_EXPIRED (err u103))
(define-constant ERR_ALREADY_EXISTS (err u104))

;; Purpose codes
(define-constant PURPOSE_TREATMENT u1)
(define-constant PURPOSE_RESEARCH u2)
(define-constant PURPOSE_INSURANCE u3)
(define-constant PURPOSE_EMERGENCY u4)
(define-constant PURPOSE_FAMILY u5)

;; Data Variables
(define-data-var consent-counter uint u0)
(define-data-var emergency-override-enabled bool true)

;; Data Maps

;; Patient consent records
(define-map consent-records
  { consent-id: uint }
  {
    patient: principal,
    accessor: principal,
    purpose: uint,
    granted-at: uint,
    expires-at: uint,
    is-active: bool,
    data-types: (string-ascii 500),
    restrictions: (string-ascii 500)
  }
)

;; Patient to their consent IDs
(define-map patient-consents
  { patient: principal }
  { consent-ids: (list 100 uint) }
)

;; Emergency access authorizations
(define-map emergency-authorizations
  { patient: principal, accessor: principal }
  { authorized: bool, authorized-at: uint }
)

;; Family member access rights
(define-map family-access
  { patient: principal, family-member: principal }
  { access-level: uint, granted-at: uint, expires-at: uint }
)

;; Research participation consent
(define-map research-consent
  { patient: principal, institution: principal }
  { consented: bool, study-id: (string-ascii 100), compensation-amount: uint, consent-date: uint }
)

;; Provider network registry
(define-map authorized-providers
  { provider: principal }
  { authorized: bool, specialty: (string-ascii 100), verified-at: uint }
)

;; Consent withdrawal tracking
(define-map withdrawal-records
  { consent-id: uint }
  { withdrawn-at: uint, reason: (string-ascii 200), notified: bool }
)

;; Public Functions

;; Grant consent to an accessor
(define-public (grant-consent (accessor principal) (purpose uint) (duration uint) (data-types (string-ascii 500)) (restrictions (string-ascii 500)))
  (let
    (
      (consent-id (+ (var-get consent-counter) u1))
      (current-block stacks-block-height)
      (expiry-block (+ current-block duration))
    )
    (asserts! (> duration u0) ERR_INVALID_PARAMS)
    (asserts! (<= purpose PURPOSE_FAMILY) ERR_INVALID_PARAMS)
    
    ;; Create consent record
    (map-set consent-records
      { consent-id: consent-id }
      {
        patient: tx-sender,
        accessor: accessor,
        purpose: purpose,
        granted-at: current-block,
        expires-at: expiry-block,
        is-active: true,
        data-types: data-types,
        restrictions: restrictions
      }
    )
    
    ;; Update patient consent list
    (let ((current-consents (default-to { consent-ids: (list) } (map-get? patient-consents { patient: tx-sender }))))
      (map-set patient-consents
        { patient: tx-sender }
        { consent-ids: (unwrap-panic (as-max-len? (append (get consent-ids current-consents) consent-id) u100)) }
      )
    )
    
    (var-set consent-counter consent-id)
    (ok consent-id)
  )
)

;; Revoke consent
(define-public (revoke-consent (consent-id uint) (reason (string-ascii 200)))
  (let ((consent (unwrap! (map-get? consent-records { consent-id: consent-id }) ERR_NOT_FOUND)))
    (asserts! (is-eq (get patient consent) tx-sender) ERR_UNAUTHORIZED)
    
    ;; Mark consent as inactive
    (map-set consent-records
      { consent-id: consent-id }
      (merge consent { is-active: false })
    )
    
    ;; Record withdrawal
    (map-set withdrawal-records
      { consent-id: consent-id }
      { withdrawn-at: stacks-block-height, reason: reason, notified: false }
    )
    
    (ok true)
  )
)

;; Authorize emergency access
(define-public (authorize-emergency-access (accessor principal))
  (begin
    (map-set emergency-authorizations
      { patient: tx-sender, accessor: accessor }
      { authorized: true, authorized-at: stacks-block-height }
    )
    (ok true)
  )
)

;; Revoke emergency access
(define-public (revoke-emergency-access (accessor principal))
  (begin
    (map-set emergency-authorizations
      { patient: tx-sender, accessor: accessor }
      { authorized: false, authorized-at: stacks-block-height }
    )
    (ok true)
  )
)

;; Grant family member access
(define-public (grant-family-access (family-member principal) (access-level uint) (duration uint))
  (begin
    (asserts! (> duration u0) ERR_INVALID_PARAMS)
    (map-set family-access
      { patient: tx-sender, family-member: family-member }
      {
        access-level: access-level,
        granted-at: stacks-block-height,
        expires-at: (+ stacks-block-height duration)
      }
    )
    (ok true)
  )
)

;; Consent to research participation
(define-public (consent-to-research (institution principal) (study-id (string-ascii 100)) (compensation uint))
  (begin
    (map-set research-consent
      { patient: tx-sender, institution: institution }
      {
        consented: true,
        study-id: study-id,
        compensation-amount: compensation,
        consent-date: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Withdraw research consent
(define-public (withdraw-research-consent (institution principal))
  (let ((consent (unwrap! (map-get? research-consent { patient: tx-sender, institution: institution }) ERR_NOT_FOUND)))
    (map-set research-consent
      { patient: tx-sender, institution: institution }
      (merge consent { consented: false })
    )
    (ok true)
  )
)

;; Register authorized provider (admin only)
(define-public (register-provider (provider principal) (specialty (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (map-set authorized-providers
      { provider: provider }
      { authorized: true, specialty: specialty, verified-at: stacks-block-height }
    )
    (ok true)
  )
)

;; Mark withdrawal notification sent
(define-public (mark-withdrawal-notified (consent-id uint))
  (let ((withdrawal (unwrap! (map-get? withdrawal-records { consent-id: consent-id }) ERR_NOT_FOUND)))
    (map-set withdrawal-records
      { consent-id: consent-id }
      (merge withdrawal { notified: true })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Check if consent is valid
(define-read-only (is-consent-valid (consent-id uint))
  (match (map-get? consent-records { consent-id: consent-id })
    consent
      (and
        (get is-active consent)
        (< stacks-block-height (get expires-at consent))
      )
    false
  )
)

;; Get consent details
(define-read-only (get-consent (consent-id uint))
  (ok (map-get? consent-records { consent-id: consent-id }))
)

;; Get patient consents
(define-read-only (get-patient-consents (patient principal))
  (ok (map-get? patient-consents { patient: patient }))
)

;; Check emergency authorization
(define-read-only (has-emergency-access (patient principal) (accessor principal))
  (match (map-get? emergency-authorizations { patient: patient, accessor: accessor })
    auth (get authorized auth)
    false
  )
)

;; Check family access
(define-read-only (has-family-access (patient principal) (family-member principal))
  (match (map-get? family-access { patient: patient, family-member: family-member })
    access
      (< stacks-block-height (get expires-at access))
    false
  )
)

;; Get research consent status
(define-read-only (get-research-consent (patient principal) (institution principal))
  (ok (map-get? research-consent { patient: patient, institution: institution }))
)

;; Check if provider is authorized
(define-read-only (is-provider-authorized (provider principal))
  (match (map-get? authorized-providers { provider: provider })
    provider-data (get authorized provider-data)
    false
  )
)

;; Get withdrawal record
(define-read-only (get-withdrawal-record (consent-id uint))
  (ok (map-get? withdrawal-records { consent-id: consent-id }))
)

;; Get consent counter
(define-read-only (get-consent-counter)
  (ok (var-get consent-counter))
)


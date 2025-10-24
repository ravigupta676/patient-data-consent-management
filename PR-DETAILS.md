## Overview

Blockchain-based patient consent management system enabling granular control over medical data sharing with healthcare providers, researchers, and insurance companies.

## Changes

### Smart Contracts

#### healthcare-consent-registry.clar (291 lines)
Complete consent management system with:
- Time-limited consent permissions with automatic expiration
- Purpose-specific restrictions (treatment, research, insurance, emergency, family)
- Emergency access authorization and revocation
- Family member access management
- Research participation consent with compensation tracking
- Provider network registration and verification
- Consent withdrawal with notification tracking

**Key Features:**
- Granular access controls with 5 purpose types
- Consent records with patient/accessor/purpose/expiration/restrictions
- Emergency override protocols with proper authorization
- Family access with time-limited permissions
- Research consent with study IDs and compensation amounts
- Provider registry with specialty and verification timestamps
- Withdrawal tracking with reasons and notification status

#### medical-data-access-auditor.clar (447 lines)
Immutable audit logging system with:
- Comprehensive access attempt logging with timestamps
- Purpose verification and party identification
- Provider credential verification system
- Research institution registration with ethics approval tracking
- Insurance company data request workflow
- Suspicious activity detection and alerting
- Patient compensation tracking for data usage
- Access pattern analysis for anomaly detection

**Key Features:**
- Immutable access logs with 5 party types and 4 status codes
- Patient access history with log IDs and total access counts
- Provider credentials with verification and access counts
- Research institution tracking with ethics approval status
- Insurance request approval workflow
- Security alert system with severity levels and investigation tracking
- Compensation tracking with payment counts and data usage metrics
- Access pattern monitoring with flagging capabilities

## Technical Details

### Data Structures
- **Maps:** 16 total data maps across both contracts
- **Constants:** 18 error codes, purpose codes, and status codes
- **Functions:** 35 public functions, 17 read-only functions, 1 private function

### Compliance Features
- Time-based consent expiration
- Audit trail immutability
- Emergency access protocols
- Patient notification systems
- Consent withdrawal procedures
- Suspicious activity detection
- Data usage compensation

### Security Considerations
- All consent changes recorded on-chain
- Access attempts logged before data access
- Emergency overrides require authorization
- Pattern-based anomaly detection
- Automatic security alerts for suspicious behavior
- Admin-only functions for provider verification

## Testing

Contracts validated with `clarinet check` - all syntax checks passed.

## Impact

### For Patients
- Complete control over medical data access
- Transparent audit trails of all access
- Compensation for research participation
- Protection against unauthorized access

### For Healthcare Providers
- Clear consent documentation
- Emergency access protocols
- Reduced compliance risk
- Efficient access verification

### For Researchers
- Ethical data access with proper consent
- Automated consent verification
- Compensation tracking
- Ethics approval documentation

### For Insurance Companies
- Patient-approved data requests
- Auditable access records
- Reduced fraud risk
- Streamlined claim verification

## Configuration

Updated `Clarinet.toml` with both contracts for development and testing.

## Future Enhancements
- Multi-signature consent for minors
- EHR system integrations
- Mobile app for consent management
- Analytics dashboards
- Automated compliance reporting

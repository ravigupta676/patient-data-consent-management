# Patient Data Consent Management

A blockchain-based system that gives patients complete control over their medical data by managing consent permissions for healthcare providers, researchers, and insurance companies.

## Overview

This project empowers patients with granular access controls and comprehensive audit trails for their medical information. The system enables patients to manage who accesses their data, for what purpose, and for how long, while maintaining compliance with healthcare regulations.

## Features

### Patient Empowerment
- **Complete Data Control**: Patients decide who accesses their medical records
- **Granular Permissions**: Set specific access levels for different data types
- **Time-Limited Access**: Define expiration dates for data sharing permissions
- **Purpose Restrictions**: Specify why data can be accessed (treatment, research, insurance)

### Access Management
- **Emergency Protocols**: Override mechanisms for critical medical situations
- **Family Member Access**: Grant permissions to family members and caregivers
- **Research Participation**: Opt-in to medical research with controlled data sharing
- **Provider Networks**: Manage authorised healthcare provider access

### Compliance & Security
- **Immutable Audit Trails**: Complete logs of all data access attempts
- **Automated Notifications**: Alert patients when their data is accessed
- **Consent Withdrawal**: Easy procedures to revoke permissions
- **Privacy Breach Detection**: Suspicious access pattern monitoring

### Value Distribution
- **Data Sharing Revenue**: Patients receive compensation for research data usage
- **Transparent Compensation**: Clear tracking of data monetisation

## Smart Contracts

### healthcare-consent-registry
Manages patient consent preferences with detailed approval workflows:
- Time-limited consent with automatic expiration
- Purpose-specific restrictions (treatment, research, insurance)
- Emergency override protocols with proper authorization
- Family member and caregiver access rights
- Research participation consent management
- Consent withdrawal procedures with notifications
- Regulatory compliance tracking

### medical-data-access-auditor
Creates comprehensive audit logs for all data access:
- Immutable access attempt records
- Purpose verification for each access
- Accessing party identification and credentials
- Patient notification systems
- Authorised provider network management
- Research institution credential verification
- Insurance company data request handling
- Suspicious activity detection and alerts
- Patient compensation tracking for data usage

## Technology Stack

- **Blockchain Platform**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet

## Use Cases

1. **Hospital Visits**: Temporary access grants for treating physicians
2. **Research Studies**: Controlled data sharing with research institutions
3. **Insurance Claims**: Limited access for claim verification
4. **Second Opinions**: Share specific records with consulting specialists
5. **Emergency Care**: Override protocols for life-threatening situations
6. **Family Caregiving**: Managed access for family members

## Benefits

### For Patients
- Full transparency and control over medical data
- Compensation for research participation
- Protection against unauthorised access
- Easy consent management

### For Healthcare Providers
- Clear consent documentation
- Reduced compliance risk
- Efficient access request processes
- Emergency access protocols

### For Researchers
- Ethical data access with proper consent
- Transparent participant engagement
- Streamlined approval processes

### For Insurance Companies
- Verified patient consent for claims
- Auditable access records
- Reduced fraud risk

## Getting Started

### Prerequisites
- Clarinet CLI
- Node.js and npm
- Stacks wallet

### Installation
```bash
git clone https://github.com/ravigupta676/patient-data-consent-management.git
cd patient-data-consent-management
npm install
```

### Development
```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Start local development environment
clarinet integrate
```

## Contract Architecture

The system uses two independent smart contracts that work together:
- **Registry**: Stores and manages consent preferences
- **Auditor**: Logs and monitors all access attempts

This separation ensures that audit logs remain independent and tamper-evident.

## Security Considerations

- All consent changes are immutably recorded on-chain
- Access attempts are logged before data access is granted
- Emergency overrides require proper authorization
- Suspicious patterns trigger automatic alerts
- Patient notifications sent for all access events

## Compliance

The system is designed to support compliance with:
- HIPAA (Health Insurance Portability and Accountability Act)
- GDPR (General Data Protection Regulation)
- HITECH (Health Information Technology for Economic and Clinical Health Act)

## Roadmap

- Multi-signature consent for minors
- Integration with major EHR systems
- Mobile app for consent management
- Analytics dashboard for patients
- Automated compliance reporting

## Contributing

Contributions are welcome! Please feel free to submit pull requests.

## License

MIT License - See LICENSE file for details

## Contact

For questions and support, please open an issue on GitHub.

---

**Note**: This is a prototype system. Always consult with legal and healthcare compliance experts before deploying in production environments.

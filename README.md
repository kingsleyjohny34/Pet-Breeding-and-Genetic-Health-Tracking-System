# Pet Breeding and Genetic Health Tracking System

A comprehensive blockchain-based system for managing pet breeding records, genetic lineage documentation, and health tracking using Clarity smart contracts.

## Overview

This system provides a transparent and immutable platform for:
- **Breeding Records Management**: Complete lineage documentation and breeding history
- **Genetic Health Tracking**: Health testing results and hereditary condition screening
- **Breeding Contracts**: Transparent terms and puppy placement agreements
- **Genetic Diversity Monitoring**: Breeding program optimization and diversity tracking
- **Breed Registry**: Coordination and certification with breed registries

## Smart Contracts

### 1. Pet Registry (`pet-registry.clar`)
- Registers individual pets with unique identifiers
- Stores basic information (breed, gender, birth date, etc.)
- Manages ownership and transfer records
- Tracks registration status and certifications

### 2. Genetic Health (`genetic-health.clar`)
- Records health testing results
- Tracks hereditary conditions and screening
- Manages health certifications and clearances
- Provides health history queries

### 3. Breeding Records (`breeding-records.clar`)
- Documents breeding events and outcomes
- Tracks lineage and pedigree information
- Records breeding pair compatibility
- Manages breeding program data

### 4. Breeding Contracts (`breeding-contracts.clar`)
- Creates transparent breeding agreements
- Manages contract terms and conditions
- Handles puppy placement and ownership transfer
- Tracks contract fulfillment and payments

### 5. Breed Registry (`breed-registry.clar`)
- Coordinates with official breed registries
- Manages breed standards and certifications
- Tracks genetic diversity metrics
- Provides breeding program optimization data

## Key Features

- **Immutable Records**: All breeding and health data stored permanently on blockchain
- **Transparency**: Public access to breeding history and health information
- **Genetic Diversity**: Automated tracking and optimization recommendations
- **Smart Contracts**: Automated breeding agreements and puppy placement
- **Health Tracking**: Comprehensive hereditary condition monitoring
- **Registry Integration**: Seamless coordination with breed registries

## Data Types

- **Pet ID**: Unique identifier for each registered pet
- **Health Records**: Test results, certifications, and screening data
- **Breeding Events**: Mating records, outcomes, and offspring tracking
- **Contracts**: Terms, conditions, and fulfillment status
- **Registry Data**: Breed standards, certifications, and diversity metrics

## Getting Started

1. Deploy the smart contracts to the Stacks blockchain
2. Register pets using the Pet Registry contract
3. Record health testing results via Genetic Health contract
4. Document breeding events through Breeding Records contract
5. Create breeding agreements using Breeding Contracts
6. Coordinate with breed registries via Breed Registry contract

## Testing

Run the comprehensive test suite:
\`\`\`bash
npm test
\`\`\`

Tests cover all contract functionality including:
- Pet registration and management
- Health record tracking
- Breeding event documentation
- Contract creation and fulfillment
- Registry coordination

## Security

- All contracts use proper access controls
- Data validation ensures integrity
- Error handling prevents invalid operations
- Immutable records provide audit trail

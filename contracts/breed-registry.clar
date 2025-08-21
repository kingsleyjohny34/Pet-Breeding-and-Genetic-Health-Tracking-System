;; Breed Registry Contract
;; Coordinates with breed registries and manages genetic diversity

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-REGISTRY-NOT-FOUND (err u501))
(define-constant ERR-INVALID-INPUT (err u502))
(define-constant ERR-DUPLICATE-REGISTRATION (err u503))
(define-constant ERR-CERTIFICATION-EXPIRED (err u504))

;; Data Variables
(define-data-var next-registry-id uint u1)
(define-data-var next-certification-id uint u1)

;; Data Maps
(define-map breed-registries
  { registry-id: uint }
  {
    registry-name: (string-ascii 100),
    registry-code: (string-ascii 10),
    contact-info: (string-ascii 200),
    is-active: bool,
    registration-fee: uint,
    certification-requirements: (string-ascii 300)
  }
)

(define-map pet-registrations
  { pet-id: uint, registry-id: uint }
  {
    registration-number: (string-ascii 50),
    registration-date: uint,
    registration-status: (string-ascii 20),
    pedigree-generations: uint,
    champion-bloodlines: uint,
    registration-fee-paid: uint
  }
)

(define-map breed-certifications
  { certification-id: uint }
  {
    pet-id: uint,
    certification-type: (string-ascii 50),
    issuing-registry: uint,
    certification-date: uint,
    expiry-date: (optional uint),
    certification-level: (string-ascii 30),
    requirements-met: (string-ascii 300),
    is-valid: bool
  }
)

(define-map genetic-diversity-metrics
  { breed-code: (string-ascii 10) }
  {
    total-registered: uint,
    active-breeding-population: uint,
    genetic-diversity-index: uint,
    inbreeding-coefficient-avg: uint,
    recommended-outcross-lines: (list 10 (string-ascii 50)),
    last-updated: uint
  }
)

(define-map breeding-recommendations
  { pet-id: uint }
  {
    genetic-compatibility-score: uint,
    recommended-matches: (list 5 uint),
    avoid-matches: (list 5 uint),
    diversity-improvement-potential: uint,
    breeding-priority: (string-ascii 20),
    last-calculated: uint
  }
)

;; Private Functions
(define-private (is-valid-registration-status (status (string-ascii 20)))
  (or (is-eq status "pending")
      (is-eq status "approved")
      (is-eq status "rejected")
      (is-eq status "expired"))
)

(define-private (is-valid-certification-level (level (string-ascii 30)))
  (or (is-eq level "basic")
      (is-eq level "advanced")
      (is-eq level "champion")
      (is-eq level "grand-champion"))
)

(define-private (is-valid-breeding-priority (priority (string-ascii 20)))
  (or (is-eq priority "high")
      (is-eq priority "medium")
      (is-eq priority "low")
      (is-eq priority "restricted"))
)

(define-private (calculate-diversity-score (inbreeding-coeff uint) (generation-depth uint))
  ;; Fixed HTML entities to use proper Clarity operators
  (if (< inbreeding-coeff u25)
    (+ u75 (/ generation-depth u2))
    (if (< inbreeding-coeff u50)
      (+ u50 (/ generation-depth u3))
      u25
    )
  )
)

;; Public Functions
(define-public (register-breed-registry
  (registry-name (string-ascii 100))
  (registry-code (string-ascii 10))
  (contact-info (string-ascii 200))
  (registration-fee uint)
  (certification-requirements (string-ascii 300))
)
  (let ((registry-id (var-get next-registry-id)))
    (asserts! (> (len registry-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len registry-code) u0) ERR-INVALID-INPUT)
    (asserts! (> (len contact-info) u0) ERR-INVALID-INPUT)
    (asserts! (> (len certification-requirements) u0) ERR-INVALID-INPUT)

    (map-set breed-registries
      { registry-id: registry-id }
      {
        registry-name: registry-name,
        registry-code: registry-code,
        contact-info: contact-info,
        is-active: true,
        registration-fee: registration-fee,
        certification-requirements: certification-requirements
      }
    )

    (var-set next-registry-id (+ registry-id u1))
    (ok registry-id)
  )
)

(define-public (register-pet-with-registry
  (pet-id uint)
  (registry-id uint)
  (registration-number (string-ascii 50))
  (pedigree-generations uint)
  (champion-bloodlines uint)
  (registration-fee-paid uint)
)
  (let ((registry-data (unwrap! (map-get? breed-registries { registry-id: registry-id }) ERR-REGISTRY-NOT-FOUND)))
    (asserts! (> pet-id u0) ERR-INVALID-INPUT)
    (asserts! (get is-active registry-data) ERR-REGISTRY-NOT-FOUND)
    (asserts! (> (len registration-number) u0) ERR-INVALID-INPUT)
    (asserts! (>= registration-fee-paid (get registration-fee registry-data)) ERR-INVALID-INPUT)

    (map-set pet-registrations
      { pet-id: pet-id, registry-id: registry-id }
      {
        registration-number: registration-number,
        registration-date: block-height,
        registration-status: "pending",
        pedigree-generations: pedigree-generations,
        champion-bloodlines: champion-bloodlines,
        registration-fee-paid: registration-fee-paid
      }
    )
    (ok true)
  )
)

(define-public (approve-registration
  (pet-id uint)
  (registry-id uint)
)
  (let ((registration-data (unwrap! (map-get? pet-registrations { pet-id: pet-id, registry-id: registry-id }) ERR-REGISTRY-NOT-FOUND)))
    (asserts! (is-eq (get registration-status registration-data) "pending") ERR-INVALID-INPUT)

    (map-set pet-registrations
      { pet-id: pet-id, registry-id: registry-id }
      (merge registration-data { registration-status: "approved" })
    )
    (ok true)
  )
)

(define-public (issue-certification
  (pet-id uint)
  (certification-type (string-ascii 50))
  (issuing-registry uint)
  (certification-level (string-ascii 30))
  (requirements-met (string-ascii 300))
  (expiry-date (optional uint))
)
  (let ((certification-id (var-get next-certification-id)))
    (asserts! (> pet-id u0) ERR-INVALID-INPUT)
    (asserts! (> (len certification-type) u0) ERR-INVALID-INPUT)
    (asserts! (is-valid-certification-level certification-level) ERR-INVALID-INPUT)
    (asserts! (> (len requirements-met) u0) ERR-INVALID-INPUT)

    (map-set breed-certifications
      { certification-id: certification-id }
      {
        pet-id: pet-id,
        certification-type: certification-type,
        issuing-registry: issuing-registry,
        certification-date: block-height,
        expiry-date: expiry-date,
        certification-level: certification-level,
        requirements-met: requirements-met,
        is-valid: true
      }
    )

    (var-set next-certification-id (+ certification-id u1))
    (ok certification-id)
  )
)

(define-public (update-genetic-diversity-metrics
  (breed-code (string-ascii 10))
  (total-registered uint)
  (active-breeding-population uint)
  (genetic-diversity-index uint)
  (inbreeding-coefficient-avg uint)
  (recommended-outcross-lines (list 10 (string-ascii 50)))
)
  (begin
    (asserts! (> (len breed-code) u0) ERR-INVALID-INPUT)
    (asserts! (> total-registered u0) ERR-INVALID-INPUT)
    ;; Fixed HTML entities to use proper Clarity operators
    (asserts! (<= active-breeding-population total-registered) ERR-INVALID-INPUT)
    (asserts! (<= genetic-diversity-index u100) ERR-INVALID-INPUT)
    (asserts! (<= inbreeding-coefficient-avg u100) ERR-INVALID-INPUT)

    (map-set genetic-diversity-metrics
      { breed-code: breed-code }
      {
        total-registered: total-registered,
        active-breeding-population: active-breeding-population,
        genetic-diversity-index: genetic-diversity-index,
        inbreeding-coefficient-avg: inbreeding-coefficient-avg,
        recommended-outcross-lines: recommended-outcross-lines,
        last-updated: block-height
      }
    )
    (ok true)
  )
)

(define-public (generate-breeding-recommendations
  (pet-id uint)
  (genetic-compatibility-score uint)
  (recommended-matches (list 5 uint))
  (avoid-matches (list 5 uint))
  (diversity-improvement-potential uint)
  (breeding-priority (string-ascii 20))
)
  (begin
    (asserts! (> pet-id u0) ERR-INVALID-INPUT)
    ;; Fixed HTML entities to use proper Clarity operators
    (asserts! (<= genetic-compatibility-score u100) ERR-INVALID-INPUT)
    (asserts! (<= diversity-improvement-potential u100) ERR-INVALID-INPUT)
    (asserts! (is-valid-breeding-priority breeding-priority) ERR-INVALID-INPUT)

    (map-set breeding-recommendations
      { pet-id: pet-id }
      {
        genetic-compatibility-score: genetic-compatibility-score,
        recommended-matches: recommended-matches,
        avoid-matches: avoid-matches,
        diversity-improvement-potential: diversity-improvement-potential,
        breeding-priority: breeding-priority,
        last-calculated: block-height
      }
    )
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-breed-registry (registry-id uint))
  (map-get? breed-registries { registry-id: registry-id })
)

(define-read-only (get-pet-registration (pet-id uint) (registry-id uint))
  (map-get? pet-registrations { pet-id: pet-id, registry-id: registry-id })
)

(define-read-only (get-breed-certification (certification-id uint))
  (map-get? breed-certifications { certification-id: certification-id })
)

(define-read-only (get-genetic-diversity-metrics (breed-code (string-ascii 10)))
  (map-get? genetic-diversity-metrics { breed-code: breed-code })
)

(define-read-only (get-breeding-recommendations (pet-id uint))
  (map-get? breeding-recommendations { pet-id: pet-id })
)

(define-read-only (get-next-registry-id)
  (var-get next-registry-id)
)

(define-read-only (get-next-certification-id)
  (var-get next-certification-id)
)

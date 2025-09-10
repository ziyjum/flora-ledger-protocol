;; Flora-Made-Archive-Protocol Decentralized System
;; Advanced distributed ledger for botanical specimen documentation and verification
;; Enables comprehensive tracking of plant materials with cryptographic authentication
;; Supports multi-institutional collaboration with fine-grained permission controls
;; Implements immutable provenance chains for scientific research integrity

;; ===============================
;; STORAGE ARCHITECTURE DEFINITIONS  
;; ===============================

;; Primary specimen database structure
(define-map flora-repository
  { specimen-id: uint }
  {
    scientific-designation: (string-ascii 80),
    repository-owner: principal,
    dimensional-metric: uint,
    registration-altitude: uint,
    scientific-description: (string-ascii 256),
    genetic-identifiers: (list 8 (string-ascii 40))
  }
)

;; Research collaboration access control matrix
(define-map researcher-permissions
  { specimen-id: uint, researcher-principal: principal }
  { access-granted: bool }
)

;; ===============================
;; PROTOCOL CONFIGURATION CONSTANTS
;; ===============================

;; System error code definitions
(define-constant ERROR_DUPLICATE_SPECIMEN (err u702))
(define-constant ERROR_INVALID_DESIGNATION (err u703))
(define-constant ERROR_UNAUTHORIZED_ACCESS (err u700))
(define-constant ERROR_SPECIMEN_NOT_FOUND (err u701))
(define-constant ERROR_INVALID_DIMENSIONS (err u704))
(define-constant ERROR_INSUFFICIENT_PRIVILEGES (err u705))
(define-constant SYSTEM_ADMINISTRATOR tx-sender)

;; Global specimen counter for unique identification
(define-data-var specimen-counter uint u0)

;; ===============================
;; INTERNAL VALIDATION MECHANISMS
;; ===============================

;; Verifies specimen record existence in repository
(define-private (specimen-record-exists (specimen-id uint))
  (is-some (map-get? flora-repository { specimen-id: specimen-id }))
)

;; Validates genetic marker format compliance
(define-private (validate-genetic-markers (markers (list 8 (string-ascii 40))))
  (and
    (> (len markers) u0)
    (<= (len markers) u8)
    (is-eq (len (filter validate-single-marker markers)) (len markers))
  )
)

;; Confirms user authority over specimen record
(define-private (verify-specimen-ownership (specimen-id uint) (owner principal))
  (match (map-get? flora-repository { specimen-id: specimen-id })
    specimen-data (is-eq (get repository-owner specimen-data) owner)
    false
  )
)

;; Extracts dimensional measurement from specimen data
(define-private (get-specimen-dimensions (specimen-id uint))
  (default-to u0 
    (get dimensional-metric 
      (map-get? flora-repository { specimen-id: specimen-id })
    )
  )
)

;; Validates individual genetic marker format
(define-private (validate-single-marker (marker (string-ascii 40)))
  (and 
    (> (len marker) u0)
    (< (len marker) u41)
  )
)

;; ===============================
;; PUBLIC ACCESS INTERFACE METHODS
;; ===============================

;; Compiles specimen information for display purposes
(define-public (compile-specimen-display (specimen-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? flora-repository { specimen-id: specimen-id }) ERROR_SPECIMEN_NOT_FOUND))
    )
    (ok {
      display-category: "Flora Archive Specimen Display",
      scientific-designation: (get scientific-designation specimen-data),
      repository-owner: (get repository-owner specimen-data),
      scientific-description: (get scientific-description specimen-data),
      genetic-identifiers: (get genetic-identifiers specimen-data)
    })
  )
)

;; Registers new botanical specimen with complete metadata
(define-public (register-botanical-specimen (designation (string-ascii 80)) (dimensions uint) (description (string-ascii 256)) (markers (list 8 (string-ascii 40))))
  (let
    (
      (specimen-id (+ (var-get specimen-counter) u1))
    )
    ;; Scientific designation validation protocols
    (asserts! (> (len designation) u0) ERROR_INVALID_DESIGNATION)
    (asserts! (< (len designation) u81) ERROR_INVALID_DESIGNATION)
    ;; Dimensional measurement validation
    (asserts! (> dimensions u0) ERROR_INVALID_DIMENSIONS)
    (asserts! (< dimensions u2000000000) ERROR_INVALID_DIMENSIONS)
    ;; Scientific description validation
    (asserts! (> (len description) u0) ERROR_INVALID_DESIGNATION)
    (asserts! (< (len description) u257) ERROR_INVALID_DESIGNATION)
    ;; Genetic marker validation
    (asserts! (validate-genetic-markers markers) ERROR_INVALID_DESIGNATION)

    ;; Commit specimen to distributed flora archive
    (map-insert flora-repository
      { specimen-id: specimen-id }
      {
        scientific-designation: designation,
        repository-owner: tx-sender,
        dimensional-metric: dimensions,
        registration-altitude: block-height,
        scientific-description: description,
        genetic-identifiers: markers
      }
    )

    ;; Initialize owner access permissions
    (map-insert researcher-permissions
      { specimen-id: specimen-id, researcher-principal: tx-sender }
      { access-granted: true }
    )

    ;; Update global specimen counter
    (var-set specimen-counter specimen-id)
    (ok specimen-id)
  )
)

;; Alternative specimen registration with restructured validation
(define-public (archive-flora-specimen (designation (string-ascii 80)) (dimensions uint) (description (string-ascii 256)) (markers (list 8 (string-ascii 40))))
  (let
    (
      (specimen-id (+ (var-get specimen-counter) u1))
    )
    ;; Scientific naming convention validation
    (asserts! (> (len designation) u0) ERROR_INVALID_DESIGNATION)
    (asserts! (< (len designation) u81) ERROR_INVALID_DESIGNATION)
    ;; Physical measurement validation
    (asserts! (> dimensions u0) ERROR_INVALID_DIMENSIONS)
    (asserts! (< dimensions u2000000000) ERROR_INVALID_DIMENSIONS)
    ;; Taxonomic description validation
    (asserts! (> (len description) u0) ERROR_INVALID_DESIGNATION)
    (asserts! (< (len description) u257) ERROR_INVALID_DESIGNATION)
    ;; Molecular marker validation
    (asserts! (validate-genetic-markers markers) ERROR_INVALID_DESIGNATION)

    ;; Store specimen in blockchain flora repository
    (map-insert flora-repository
      { specimen-id: specimen-id }
      {
        scientific-designation: designation,
        repository-owner: tx-sender,
        dimensional-metric: dimensions,
        registration-altitude: block-height,
        scientific-description: description,
        genetic-identifiers: markers
      }
    )

    ;; Establish initial access control
    (map-insert researcher-permissions
      { specimen-id: specimen-id, researcher-principal: tx-sender }
      { access-granted: true }
    )

    ;; Increment specimen tracking counter
    (var-set specimen-counter specimen-id)
    (ok specimen-id)
  )
)

;; Modifies existing specimen record with updated information
(define-public (modify-specimen-record (specimen-id uint) (updated-designation (string-ascii 80)) (updated-dimensions uint) (updated-description (string-ascii 256)) (updated-markers (list 8 (string-ascii 40))))
  (let
    (
      (specimen-data (unwrap! (map-get? flora-repository { specimen-id: specimen-id }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Verify specimen existence and ownership privileges
    (asserts! (specimen-record-exists specimen-id) ERROR_SPECIMEN_NOT_FOUND)
    (asserts! (is-eq (get repository-owner specimen-data) tx-sender) ERROR_INSUFFICIENT_PRIVILEGES)

    ;; Validate updated specimen information
    (asserts! (> (len updated-designation) u0) ERROR_INVALID_DESIGNATION)
    (asserts! (< (len updated-designation) u81) ERROR_INVALID_DESIGNATION)
    (asserts! (> updated-dimensions u0) ERROR_INVALID_DIMENSIONS)
    (asserts! (< updated-dimensions u2000000000) ERROR_INVALID_DIMENSIONS)
    (asserts! (> (len updated-description) u0) ERROR_INVALID_DESIGNATION)
    (asserts! (< (len updated-description) u257) ERROR_INVALID_DESIGNATION)
    (asserts! (validate-genetic-markers updated-markers) ERROR_INVALID_DESIGNATION)

    ;; Apply modifications to specimen record
    (map-set flora-repository
      { specimen-id: specimen-id }
      (merge specimen-data { 
        scientific-designation: updated-designation, 
        dimensional-metric: updated-dimensions, 
        scientific-description: updated-description, 
        genetic-identifiers: updated-markers 
      })
    )
    (ok true)
  )
)

;; Removes specimen from flora archive permanently  
(define-public (remove-specimen-record (specimen-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? flora-repository { specimen-id: specimen-id }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Verify specimen existence and removal authority
    (asserts! (specimen-record-exists specimen-id) ERROR_SPECIMEN_NOT_FOUND)
    (asserts! (is-eq (get repository-owner specimen-data) tx-sender) ERROR_INSUFFICIENT_PRIVILEGES)

    ;; Execute permanent specimen removal
    (map-delete flora-repository { specimen-id: specimen-id })
    (ok true)
  )
)

;; ===============================
;; OPTIMIZED QUERY FUNCTIONS
;; ===============================

;; Retrieves core specimen data with minimal computational cost
(define-public (fetch-specimen-essentials (specimen-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? flora-repository { specimen-id: specimen-id }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Return essential specimen metadata
    (ok {
      scientific-designation: (get scientific-designation specimen-data),
      repository-owner: (get repository-owner specimen-data),
      dimensional-metric: (get dimensional-metric specimen-data)
    })
  )
)

;; Constructs comprehensive specimen visualization dataset
(define-public (build-specimen-visualization (specimen-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? flora-repository { specimen-id: specimen-id }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Assemble complete visualization data package
    (ok {
      designation: (get scientific-designation specimen-data),
      owner: (get repository-owner specimen-data),
      dimensions: (get dimensional-metric specimen-data),
      description: (get scientific-description specimen-data),
      markers: (get genetic-identifiers specimen-data)
    })
  )
)

;; Ultra-lightweight specimen identifier query
(define-public (get-specimen-minimal (specimen-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? flora-repository { specimen-id: specimen-id }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Return minimal identification data
    (ok {
      scientific-designation: (get scientific-designation specimen-data),
      repository-owner: (get repository-owner specimen-data)
    })
  )
)

;; Extracts scientific description field exclusively
(define-public (retrieve-scientific-description (specimen-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? flora-repository { specimen-id: specimen-id }) ERROR_SPECIMEN_NOT_FOUND))
    )
    (ok (get scientific-description specimen-data))
  )
)

;; Comprehensive parameter validation for specimen registration
(define-public (validate-registration-parameters (designation (string-ascii 80)) (dimensions uint) (description (string-ascii 256)) (markers (list 8 (string-ascii 40))))
  (begin
    ;; Scientific designation validation
    (asserts! (> (len designation) u0) ERROR_INVALID_DESIGNATION)
    (asserts! (< (len designation) u81) ERROR_INVALID_DESIGNATION)
    ;; Dimensional measurement validation
    (asserts! (> dimensions u0) ERROR_INVALID_DIMENSIONS)
    (asserts! (< dimensions u2000000000) ERROR_INVALID_DIMENSIONS)
    ;; Scientific description validation  
    (asserts! (> (len description) u0) ERROR_INVALID_DESIGNATION)
    (asserts! (< (len description) u257) ERROR_INVALID_DESIGNATION)
    ;; Genetic marker validation
    (asserts! (validate-genetic-markers markers) ERROR_INVALID_DESIGNATION)
    (ok true)
  )
)

;; Additional specimen metadata retrieval function
(define-public (extract-specimen-metadata (specimen-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? flora-repository { specimen-id: specimen-id }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Return extended metadata package
    (ok {
      registration-height: (get registration-altitude specimen-data),
      dimensional-reading: (get dimensional-metric specimen-data),
      genetic-profile: (get genetic-identifiers specimen-data)
    })
  )
)

;; Research collaboration permission checker
(define-public (verify-research-access (specimen-id uint) (researcher principal))
  (let
    (
      (permission-data (map-get? researcher-permissions { specimen-id: specimen-id, researcher-principal: researcher }))
    )
    (ok (default-to false (get access-granted permission-data)))
  )
)

;; Current specimen counter retrieval
(define-public (get-total-specimens)
  (ok (var-get specimen-counter))
)



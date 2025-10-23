;; Real Estate Drone Services Platform
;; Manages flight planning, media capture, video editing, and delivery

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROJECT-NOT-FOUND (err u101))
(define-constant ERR-INVALID-STATUS (err u102))
(define-constant ERR-MEDIA-NOT-FOUND (err u103))

;; Data variables
(define-data-var project-counter uint u0)

;; Data maps
(define-map projects
    uint
    {
        property-address: (string-ascii 200),
        operator: principal,
        client: principal,
        flight-date: uint,
        status: (string-ascii 20),
        media-count: uint,
        delivery-hash: (optional (string-ascii 64)),
        completed-date: (optional uint)
    }
)

(define-map media-files
    {project-id: uint, media-id: uint}
    {
        file-type: (string-ascii 20),
        capture-hash: (string-ascii 64),
        edited-hash: (optional (string-ascii 64)),
        resolution: (string-ascii 20),
        duration: (optional uint)
    }
)

(define-map project-media-counter uint uint)

;; Public functions
(define-public (create-project (property-address (string-ascii 200)) (operator principal) (client principal) (flight-date uint))
    (let
        (
            (project-id (+ (var-get project-counter) u1))
        )
        (map-set projects project-id {
            property-address: property-address,
            operator: operator,
            client: client,
            flight-date: flight-date,
            status: "planned",
            media-count: u0,
            delivery-hash: none,
            completed-date: none
        })
        (var-set project-counter project-id)
        (map-set project-media-counter project-id u0)
        (ok project-id)
    )
)

(define-public (start-flight (project-id uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
        )
        (asserts! (is-eq tx-sender (get operator project)) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (get status project) "planned") ERR-INVALID-STATUS)
        
        (map-set projects project-id (merge project {status: "in-flight"}))
        (ok true)
    )
)

(define-public (add-media (project-id uint) (file-type (string-ascii 20)) (capture-hash (string-ascii 64)) (resolution (string-ascii 20)) (duration (optional uint)))
    (let
        (
            (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
            (media-counter (default-to u0 (map-get? project-media-counter project-id)))
            (new-media-id (+ media-counter u1))
        )
        (asserts! (is-eq tx-sender (get operator project)) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (get status project) "in-flight") ERR-INVALID-STATUS)
        
        (map-set media-files {project-id: project-id, media-id: new-media-id} {
            file-type: file-type,
            capture-hash: capture-hash,
            edited-hash: none,
            resolution: resolution,
            duration: duration
        })
        
        (map-set project-media-counter project-id new-media-id)
        (map-set projects project-id (merge project {media-count: new-media-id}))
        (ok new-media-id)
    )
)

(define-public (update-edited-media (project-id uint) (media-id uint) (edited-hash (string-ascii 64)))
    (let
        (
            (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
            (media (unwrap! (map-get? media-files {project-id: project-id, media-id: media-id}) ERR-MEDIA-NOT-FOUND))
        )
        (asserts! (is-eq tx-sender (get operator project)) ERR-NOT-AUTHORIZED)
        
        (map-set media-files {project-id: project-id, media-id: media-id} 
            (merge media {edited-hash: (some edited-hash)}))
        (ok true)
    )
)

(define-public (complete-delivery (project-id uint) (delivery-hash (string-ascii 64)))
    (let
        (
            (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
        )
        (asserts! (is-eq tx-sender (get operator project)) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (get status project) "in-flight") ERR-INVALID-STATUS)
        
        (map-set projects project-id (merge project {
            status: "delivered",
            delivery-hash: (some delivery-hash),
            completed-date: (some stacks-block-height)
        }))
        (ok true)
    )
)

;; Read-only functions
(define-read-only (get-project (project-id uint))
    (map-get? projects project-id)
)

(define-read-only (get-media (project-id uint) (media-id uint))
    (map-get? media-files {project-id: project-id, media-id: media-id})
)

(define-read-only (get-project-count)
    (var-get project-counter)
)


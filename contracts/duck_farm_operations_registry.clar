;; title: duck_farm_operations_registry
;; version: 1.0.0
;; summary: Smart contract for Duck Farm Operations Registry

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-INVALID-INPUT u400)
(define-constant ERR-ALREADY-EXISTS u409)

(define-map farms
  { farm-id: uint }
  {
    owner: principal,
    name: (string-ascii 50),
    location: (string-ascii 100),
    duck-count: uint,
    created-at: uint,
    active: bool
  }
)

(define-map farm-operations
  { operation-id: uint }
  {
    farm-id: uint,
    operation-type: (string-ascii 30),
    description: (string-ascii 200),
    timestamp: uint,
    operator: principal,
    status: (string-ascii 20)
  }
)

(define-map farm-health-records
  { record-id: uint }
  {
    farm-id: uint,
    ducks-healthy: uint,
    ducks-sick: uint,
    recorded-at: uint,
    notes: (string-ascii 150)
  }
)

(define-data-var next-farm-id uint u1)
(define-data-var next-operation-id uint u1)
(define-data-var next-record-id uint u1)

(define-public (register-farm (name (string-ascii 50)) (location (string-ascii 100)) (initial-ducks uint))
  (let
    ((farm-id (var-get next-farm-id)))
    (if (> initial-ducks u0)
      (begin
        (map-set farms
          { farm-id: farm-id }
          {
            owner: tx-sender,
            name: name,
            location: location,
            duck-count: initial-ducks,
            created-at: burn-block-height,
            active: true
          }
        )
        (var-set next-farm-id (+ farm-id u1))
        (ok farm-id)
      )
      (err ERR-INVALID-INPUT)
    )
  )
)

(define-public (log-operation (farm-id uint) (operation-type (string-ascii 30)) (description (string-ascii 200)))
  (let
    ((farm (map-get? farms { farm-id: farm-id }))
     (op-id (var-get next-operation-id)))
    (match farm
      farm-data
        (if (is-eq (get owner farm-data) tx-sender)
          (begin
            (map-set farm-operations
              { operation-id: op-id }
              {
                farm-id: farm-id,
                operation-type: operation-type,
                description: description,
                timestamp: burn-block-height,
                operator: tx-sender,
                status: "completed"
              }
            )
            (var-set next-operation-id (+ op-id u1))
            (ok op-id)
          )
          (err ERR-UNAUTHORIZED)
        )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (record-health (farm-id uint) (healthy uint) (sick uint) (notes (string-ascii 150)))
  (let
    ((farm (map-get? farms { farm-id: farm-id }))
     (record-id (var-get next-record-id)))
    (match farm
      farm-data
        (if (is-eq (get owner farm-data) tx-sender)
          (begin
            (map-set farm-health-records
              { record-id: record-id }
              {
                farm-id: farm-id,
                ducks-healthy: healthy,
                ducks-sick: sick,
                recorded-at: burn-block-height,
                notes: notes
              }
            )
            (var-set next-record-id (+ record-id u1))
            (ok record-id)
          )
          (err ERR-UNAUTHORIZED)
        )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (update-duck-count (farm-id uint) (new-count uint))
  (let
    ((farm (map-get? farms { farm-id: farm-id })))
    (match farm
      farm-data
        (if (is-eq (get owner farm-data) tx-sender)
          (begin
            (map-set farms
              { farm-id: farm-id }
              (merge farm-data { duck-count: new-count })
            )
            (ok true)
          )
          (err ERR-UNAUTHORIZED)
        )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (deactivate-farm (farm-id uint))
  (let
    ((farm (map-get? farms { farm-id: farm-id })))
    (match farm
      farm-data
        (if (is-eq (get owner farm-data) tx-sender)
          (begin
            (map-set farms
              { farm-id: farm-id }
              (merge farm-data { active: false })
            )
            (ok true)
          )
          (err ERR-UNAUTHORIZED)
        )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-read-only (get-farm (farm-id uint))
  (map-get? farms { farm-id: farm-id })
)

(define-read-only (get-operation (operation-id uint))
  (map-get? farm-operations { operation-id: operation-id })
)

(define-read-only (get-health-record (record-id uint))
  (map-get? farm-health-records { record-id: record-id })
)

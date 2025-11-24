;; Crapulent - Decentralized Radio Station Network
;; A Web3 broadcasting platform with ad revenue distribution, listener staking, and quality consensus

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-STATION-EXISTS (err u101))
(define-constant ERR-STATION-NOT-FOUND (err u102))
(define-constant ERR-INSUFFICIENT-STAKE (err u103))
(define-constant ERR-INVALID-AMOUNT (err u104))
(define-constant ERR-AD-SLOT-TAKEN (err u105))
(define-constant ERR-BROADCAST-NOT-ACTIVE (err u106))
(define-constant ERR-ALREADY-LISTENING (err u107))
(define-constant ERR-NOT-LISTENING (err u108))
(define-constant ERR-INVALID-RATING (err u109))
(define-constant ERR-ALREADY-RATED (err u110))
(define-constant ERR-INVALID-DURATION (err u111))
(define-constant ERR-AD-NOT-FOUND (err u112))
(define-constant ERR-COOLDOWN-ACTIVE (err u113))
(define-constant ERR-INSUFFICIENT-BALANCE (err u114))

;; Minimum stake requirements
(define-constant MIN-BROADCASTER-STAKE u1000000) ;; 1 STX
(define-constant MIN-LISTENER-STAKE u100000) ;; 0.1 STX
(define-constant MIN-AD-BUDGET u500000) ;; 0.5 STX

;; Revenue distribution percentages (in basis points, 10000 = 100%)
(define-constant BROADCASTER-SHARE u6000) ;; 60%
(define-constant LISTENER-SHARE u3000) ;; 30%
(define-constant PROTOCOL-SHARE u1000) ;; 10%

;; Timing constants
(define-constant BROADCAST-COOLDOWN u144) ;; ~24 hours in blocks
(define-constant RATING-WINDOW u1008) ;; ~7 days in blocks

;; Data Variables
(define-data-var total-stations uint u0)
(define-data-var total-broadcasts uint u0)
(define-data-var total-ad-revenue uint u0)
(define-data-var protocol-treasury uint u0)

;; Data Maps

;; Station registry
(define-map stations
    { station-id: uint }
    {
        broadcaster: principal,
        name: (string-ascii 50),
        genre: (string-ascii 30),
        stake-amount: uint,
        total-listeners: uint,
        total-broadcasts: uint,
        quality-score: uint, ;; Average rating * 100
        is-active: bool,
        created-at: uint,
        last-broadcast: uint
    }
)

;; Broadcaster stakes
(define-map broadcaster-stakes
    { broadcaster: principal }
    {
        total-staked: uint,
        stations-owned: uint,
        earnings: uint,
        last-claim: uint
    }
)

;; Active broadcasts
(define-map broadcasts
    { broadcast-id: uint }
    {
        station-id: uint,
        broadcaster: principal,
        content-hash: (string-ascii 64), ;; IPFS or content identifier
        start-block: uint,
        end-block: uint,
        listener-count: uint,
        total-ad-slots: uint,
        filled-ad-slots: uint,
        revenue-generated: uint,
        is-complete: bool
    }
)

;; Listener sessions
(define-map listener-sessions
    { listener: principal, broadcast-id: uint }
    {
        stake-amount: uint,
        join-block: uint,
        leave-block: uint,
        rewards-earned: uint,
        has-rated: bool,
        rating: uint
    }
)

;; Listener stakes and rewards
(define-map listener-accounts
    { listener: principal }
    {
        total-staked: uint,
        total-rewards: uint,
        active-sessions: uint,
        broadcasts-attended: uint,
        last-claim: uint
    }
)

;; Advertisement slots
(define-map ad-slots
    { ad-id: uint }
    {
        broadcast-id: uint,
        advertiser: principal,
        budget: uint,
        duration: uint, ;; In seconds
        content-hash: (string-ascii 64),
        impressions: uint,
        play-timestamp: uint,
        is-played: bool
    }
)

;; Advertiser accounts
(define-map advertiser-accounts
    { advertiser: principal }
    {
        total-spent: uint,
        total-ads: uint,
        active-campaigns: uint
    }
)

;; Station name uniqueness check
(define-map station-names
    { name: (string-ascii 50) }
    { station-id: uint }
)

;; Broadcast ratings aggregation
(define-map broadcast-ratings
    { broadcast-id: uint }
    {
        total-ratings: uint,
        rating-sum: uint,
        average-rating: uint
    }
)

;; Read-only functions

(define-read-only (get-station (station-id uint))
    (map-get? stations { station-id: station-id })
)

(define-read-only (get-broadcast (broadcast-id uint))
    (map-get? broadcasts { broadcast-id: broadcast-id })
)

(define-read-only (get-listener-session (listener principal) (broadcast-id uint))
    (map-get? listener-sessions { listener: listener, broadcast-id: broadcast-id })
)

(define-read-only (get-broadcaster-stake (broadcaster principal))
    (map-get? broadcaster-stakes { broadcaster: broadcaster })
)

(define-read-only (get-listener-account (listener principal))
    (map-get? listener-accounts { listener: listener })
)

(define-read-only (get-ad-slot (ad-id uint))
    (map-get? ad-slots { ad-id: ad-id })
)

(define-read-only (get-advertiser-account (advertiser principal))
    (map-get? advertiser-accounts { advertiser: advertiser })
)

(define-read-only (get-broadcast-rating (broadcast-id uint))
    (map-get? broadcast-ratings { broadcast-id: broadcast-id })
)

(define-read-only (get-protocol-stats)
    (ok {
        total-stations: (var-get total-stations),
        total-broadcasts: (var-get total-broadcasts),
        total-ad-revenue: (var-get total-ad-revenue),
        protocol-treasury: (var-get protocol-treasury)
    })
)

(define-read-only (calculate-listener-rewards (broadcast-id uint) (listener principal))
    (let
        (
            (session (unwrap! (get-listener-session listener broadcast-id) (err u0)))
            (broadcast (unwrap! (get-broadcast broadcast-id) (err u0)))
            (listener-pool (/ (* (get revenue-generated broadcast) LISTENER-SHARE) u10000))
            (listener-stake (get stake-amount session))
            (total-listener-stakes (get-total-listener-stakes broadcast-id))
        )
        (if (> total-listener-stakes u0)
            (ok (/ (* listener-pool listener-stake) total-listener-stakes))
            (ok u0)
        )
    )
)

;; Helper function to calculate total listener stakes for a broadcast
(define-read-only (get-total-listener-stakes (broadcast-id uint))
    ;; In production, this would aggregate all listener stakes
    ;; For now, returning a placeholder that would be tracked
    u1000000
)

(define-read-only (get-station-quality-score (station-id uint))
    (match (get-station station-id)
        station (ok (get quality-score station))
        (err ERR-STATION-NOT-FOUND)
    )
)

;; Private helper functions

(define-private (min-uint (a uint) (b uint))
    (if (<= a b) a b)
)

(define-private (max-uint (a uint) (b uint))
    (if (>= a b) a b)
)

;; Public functions

;; Create a new radio station
(define-public (create-station (name (string-ascii 50)) (genre (string-ascii 30)))
    (let
        (
            (station-id (+ (var-get total-stations) u1))
            (existing-name (map-get? station-names { name: name }))
        )
        ;; Check if name is already taken
        (asserts! (is-none existing-name) ERR-STATION-EXISTS)
        
        ;; Transfer stake from broadcaster
        (try! (stx-transfer? MIN-BROADCASTER-STAKE tx-sender (as-contract tx-sender)))
        
        ;; Create station record
        (map-set stations
            { station-id: station-id }
            {
                broadcaster: tx-sender,
                name: name,
                genre: genre,
                stake-amount: MIN-BROADCASTER-STAKE,
                total-listeners: u0,
                total-broadcasts: u0,
                quality-score: u500, ;; Start with 5.0 rating
                is-active: true,
                created-at: stacks-block-height,
                last-broadcast: u0
            }
        )
        
        ;; Register station name
        (map-set station-names { name: name } { station-id: station-id })
        
        ;; Update broadcaster stakes
        (match (get-broadcaster-stake tx-sender)
            existing-stake (map-set broadcaster-stakes
                { broadcaster: tx-sender }
                {
                    total-staked: (+ (get total-staked existing-stake) MIN-BROADCASTER-STAKE),
                    stations-owned: (+ (get stations-owned existing-stake) u1),
                    earnings: (get earnings existing-stake),
                    last-claim: (get last-claim existing-stake)
                }
            )
            (map-set broadcaster-stakes
                { broadcaster: tx-sender }
                {
                    total-staked: MIN-BROADCASTER-STAKE,
                    stations-owned: u1,
                    earnings: u0,
                    last-claim: stacks-block-height
                }
            )
        )
        
        ;; Update total stations
        (var-set total-stations station-id)
        
        (ok station-id)
    )
)

;; Start a new broadcast
(define-public (start-broadcast 
    (station-id uint) 
    (content-hash (string-ascii 64))
    (duration uint)
    (total-slots uint))
    (let
        (
            (station (unwrap! (get-station station-id) ERR-STATION-NOT-FOUND))
            (broadcast-id (+ (var-get total-broadcasts) u1))
            (end-block (+ stacks-block-height duration))
        )
        ;; Verify broadcaster owns the station
        (asserts! (is-eq tx-sender (get broadcaster station)) ERR-NOT-AUTHORIZED)
        
        ;; Check if station is active
        (asserts! (get is-active station) ERR-BROADCAST-NOT-ACTIVE)
        
        ;; Check cooldown period
        (asserts! 
            (or 
                (is-eq (get last-broadcast station) u0)
                (>= stacks-block-height (+ (get last-broadcast station) BROADCAST-COOLDOWN))
            )
            ERR-COOLDOWN-ACTIVE
        )
        
        ;; Verify duration is valid
        (asserts! (> duration u0) ERR-INVALID-DURATION)
        
        ;; Create broadcast record
        (map-set broadcasts
            { broadcast-id: broadcast-id }
            {
                station-id: station-id,
                broadcaster: tx-sender,
                content-hash: content-hash,
                start-block: stacks-block-height,
                end-block: end-block,
                listener-count: u0,
                total-ad-slots: total-slots,
                filled-ad-slots: u0,
                revenue-generated: u0,
                is-complete: false
            }
        )
        
        ;; Initialize broadcast ratings
        (map-set broadcast-ratings
            { broadcast-id: broadcast-id }
            {
                total-ratings: u0,
                rating-sum: u0,
                average-rating: u0
            }
        )
        
        ;; Update station
        (map-set stations
            { station-id: station-id }
            (merge station {
                total-broadcasts: (+ (get total-broadcasts station) u1),
                last-broadcast: stacks-block-height
            })
        )
        
        ;; Update total broadcasts
        (var-set total-broadcasts broadcast-id)
        
        (ok broadcast-id)
    )
)

;; Join a broadcast as a listener
(define-public (join-broadcast (broadcast-id uint) (stake-amount uint))
    (let
        (
            (broadcast (unwrap! (get-broadcast broadcast-id) ERR-STATION-NOT-FOUND))
            (existing-session (map-get? listener-sessions { listener: tx-sender, broadcast-id: broadcast-id }))
        )
        ;; Check if broadcast is active
        (asserts! (< stacks-block-height (get end-block broadcast)) ERR-BROADCAST-NOT-ACTIVE)
        
        ;; Check if already listening
        (asserts! (is-none existing-session) ERR-ALREADY-LISTENING)
        
        ;; Verify minimum stake
        (asserts! (>= stake-amount MIN-LISTENER-STAKE) ERR-INSUFFICIENT-STAKE)
        
        ;; Transfer stake from listener
        (try! (stx-transfer? stake-amount tx-sender (as-contract tx-sender)))
        
        ;; Create listener session
        (map-set listener-sessions
            { listener: tx-sender, broadcast-id: broadcast-id }
            {
                stake-amount: stake-amount,
                join-block: stacks-block-height,
                leave-block: u0,
                rewards-earned: u0,
                has-rated: false,
                rating: u0
            }
        )
        
        ;; Update listener account
        (match (get-listener-account tx-sender)
            existing-account (map-set listener-accounts
                { listener: tx-sender }
                {
                    total-staked: (+ (get total-staked existing-account) stake-amount),
                    total-rewards: (get total-rewards existing-account),
                    active-sessions: (+ (get active-sessions existing-account) u1),
                    broadcasts-attended: (get broadcasts-attended existing-account),
                    last-claim: (get last-claim existing-account)
                }
            )
            (map-set listener-accounts
                { listener: tx-sender }
                {
                    total-staked: stake-amount,
                    total-rewards: u0,
                    active-sessions: u1,
                    broadcasts-attended: u0,
                    last-claim: stacks-block-height
                }
            )
        )
        
        ;; Update broadcast listener count
        (map-set broadcasts
            { broadcast-id: broadcast-id }
            (merge broadcast {
                listener-count: (+ (get listener-count broadcast) u1)
            })
        )
        
        (ok true)
    )
)

;; Leave a broadcast
(define-public (leave-broadcast (broadcast-id uint))
    (let
        (
            (session (unwrap! (get-listener-session tx-sender broadcast-id) ERR-NOT-LISTENING))
            (listener-account (unwrap! (get-listener-account tx-sender) ERR-NOT-LISTENING))
        )
        ;; Update session
        (map-set listener-sessions
            { listener: tx-sender, broadcast-id: broadcast-id }
            (merge session {
                leave-block: stacks-block-height
            })
        )
        
        ;; Update listener account
        (map-set listener-accounts
            { listener: tx-sender }
            (merge listener-account {
                active-sessions: (- (get active-sessions listener-account) u1),
                broadcasts-attended: (+ (get broadcasts-attended listener-account) u1)
            })
        )
        
        (ok true)
    )
)

;; Rate a broadcast
(define-public (rate-broadcast (broadcast-id uint) (rating uint))
    (let
        (
            (session (unwrap! (get-listener-session tx-sender broadcast-id) ERR-NOT-LISTENING))
            (broadcast (unwrap! (get-broadcast broadcast-id) ERR-STATION-NOT-FOUND))
            (ratings (unwrap! (get-broadcast-rating broadcast-id) ERR-STATION-NOT-FOUND))
            (station (unwrap! (get-station (get station-id broadcast)) ERR-STATION-NOT-FOUND))
        )
        ;; Verify rating is valid (1-10)
        (asserts! (and (>= rating u1) (<= rating u10)) ERR-INVALID-RATING)
        
        ;; Check if already rated
        (asserts! (not (get has-rated session)) ERR-ALREADY-RATED)
        
        ;; Check if within rating window
        (asserts! 
            (< stacks-block-height (+ (get end-block broadcast) RATING-WINDOW))
            ERR-INVALID-RATING
        )
        
        ;; Update session
        (map-set listener-sessions
            { listener: tx-sender, broadcast-id: broadcast-id }
            (merge session {
                has-rated: true,
                rating: rating
            })
        )
        
        ;; Update broadcast ratings
        (let
            (
                (new-total (+ (get total-ratings ratings) u1))
                (new-sum (+ (get rating-sum ratings) rating))
                (new-average (/ (* new-sum u100) new-total))
            )
            (map-set broadcast-ratings
                { broadcast-id: broadcast-id }
                {
                    total-ratings: new-total,
                    rating-sum: new-sum,
                    average-rating: new-average
                }
            )
            
            ;; Update station quality score (weighted average)
            (let
                (
                    (current-score (get quality-score station))
                    (broadcast-count (get total-broadcasts station))
                    (updated-score (/ (+ (* current-score (- broadcast-count u1)) new-average) broadcast-count))
                )
                (map-set stations
                    { station-id: (get station-id broadcast) }
                    (merge station {
                        quality-score: updated-score
                    })
                )
            )
        )
        
        (ok true)
    )
)

;; Purchase ad slot
(define-public (purchase-ad-slot 
    (broadcast-id uint)
    (budget uint)
    (duration uint)
    (content-hash (string-ascii 64)))
    (let
        (
            (broadcast (unwrap! (get-broadcast broadcast-id) ERR-STATION-NOT-FOUND))
            (ad-id (+ (var-get total-broadcasts) (get filled-ad-slots broadcast) u1))
        )
        ;; Check if broadcast is active
        (asserts! (< stacks-block-height (get end-block broadcast)) ERR-BROADCAST-NOT-ACTIVE)
        
        ;; Check if ad slots available
        (asserts! 
            (< (get filled-ad-slots broadcast) (get total-ad-slots broadcast))
            ERR-AD-SLOT-TAKEN
        )
        
        ;; Verify minimum budget
        (asserts! (>= budget MIN-AD-BUDGET) ERR-INVALID-AMOUNT)
        
        ;; Transfer ad budget
        (try! (stx-transfer? budget tx-sender (as-contract tx-sender)))
        
        ;; Create ad slot
        (map-set ad-slots
            { ad-id: ad-id }
            {
                broadcast-id: broadcast-id,
                advertiser: tx-sender,
                budget: budget,
                duration: duration,
                content-hash: content-hash,
                impressions: u0,
                play-timestamp: u0,
                is-played: false
            }
        )
        
        ;; Update advertiser account
        (match (get-advertiser-account tx-sender)
            existing-account (map-set advertiser-accounts
                { advertiser: tx-sender }
                {
                    total-spent: (+ (get total-spent existing-account) budget),
                    total-ads: (+ (get total-ads existing-account) u1),
                    active-campaigns: (+ (get active-campaigns existing-account) u1)
                }
            )
            (map-set advertiser-accounts
                { advertiser: tx-sender }
                {
                    total-spent: budget,
                    total-ads: u1,
                    active-campaigns: u1
                }
            )
        )
        
        ;; Update broadcast
        (map-set broadcasts
            { broadcast-id: broadcast-id }
            (merge broadcast {
                filled-ad-slots: (+ (get filled-ad-slots broadcast) u1),
                revenue-generated: (+ (get revenue-generated broadcast) budget)
            })
        )
        
        ;; Update total ad revenue
        (var-set total-ad-revenue (+ (var-get total-ad-revenue) budget))
        
        (ok ad-id)
    )
)

;; Complete broadcast and distribute revenue
(define-public (complete-broadcast (broadcast-id uint))
    (let
        (
            (broadcast (unwrap! (get-broadcast broadcast-id) ERR-STATION-NOT-FOUND))
            (station (unwrap! (get-station (get station-id broadcast)) ERR-STATION-NOT-FOUND))
        )
        ;; Verify broadcaster owns the broadcast
        (asserts! (is-eq tx-sender (get broadcaster broadcast)) ERR-NOT-AUTHORIZED)
        
        ;; Check if broadcast has ended
        (asserts! (>= stacks-block-height (get end-block broadcast)) ERR-BROADCAST-NOT-ACTIVE)
        
        ;; Check if already completed
        (asserts! (not (get is-complete broadcast)) ERR-BROADCAST-NOT-ACTIVE)
        
        ;; Calculate revenue shares
        (let
            (
                (total-revenue (get revenue-generated broadcast))
                (broadcaster-revenue (/ (* total-revenue BROADCASTER-SHARE) u10000))
                (listener-revenue (/ (* total-revenue LISTENER-SHARE) u10000))
                (protocol-revenue (/ (* total-revenue PROTOCOL-SHARE) u10000))
            )
            ;; Transfer broadcaster revenue
            (try! (as-contract (stx-transfer? broadcaster-revenue tx-sender (get broadcaster broadcast))))
            
            ;; Update protocol treasury
            (var-set protocol-treasury (+ (var-get protocol-treasury) protocol-revenue))
            
            ;; Update broadcaster stakes
            (match (get-broadcaster-stake (get broadcaster broadcast))
                stake-info (map-set broadcaster-stakes
                    { broadcaster: (get broadcaster broadcast) }
                    (merge stake-info {
                        earnings: (+ (get earnings stake-info) broadcaster-revenue)
                    })
                )
                false
            )
            
            ;; Mark broadcast as complete
            (map-set broadcasts
                { broadcast-id: broadcast-id }
                (merge broadcast {
                    is-complete: true
                })
            )
            
            (ok {
                broadcaster-revenue: broadcaster-revenue,
                listener-revenue: listener-revenue,
                protocol-revenue: protocol-revenue
            })
        )
    )
)

;; Claim listener rewards
(define-public (claim-listener-rewards (broadcast-id uint))
    (let
        (
            (session (unwrap! (get-listener-session tx-sender broadcast-id) ERR-NOT-LISTENING))
            (broadcast (unwrap! (get-broadcast broadcast-id) ERR-STATION-NOT-FOUND))
            (listener-account (unwrap! (get-listener-account tx-sender) ERR-NOT-LISTENING))
        )
        ;; Check if broadcast is complete
        (asserts! (get is-complete broadcast) ERR-BROADCAST-NOT-ACTIVE)
        
        ;; Check if rewards already claimed
        (asserts! (is-eq (get rewards-earned session) u0) ERR-NOT-AUTHORIZED)
        
        ;; Calculate rewards
        (let
            (
                (rewards (unwrap! (calculate-listener-rewards broadcast-id tx-sender) ERR-INVALID-AMOUNT))
                (stake-return (get stake-amount session))
                (total-payout (+ rewards stake-return))
            )
            ;; Transfer rewards and stake back
            (try! (as-contract (stx-transfer? total-payout tx-sender tx-sender)))
            
            ;; Update session
            (map-set listener-sessions
                { listener: tx-sender, broadcast-id: broadcast-id }
                (merge session {
                    rewards-earned: rewards
                })
            )
            
            ;; Update listener account
            (map-set listener-accounts
                { listener: tx-sender }
                (merge listener-account {
                    total-staked: (- (get total-staked listener-account) stake-return),
                    total-rewards: (+ (get total-rewards listener-account) rewards),
                    last-claim: stacks-block-height
                })
            )
            
            (ok total-payout)
        )
    )
)

;; Additional stake to station
(define-public (add-station-stake (station-id uint) (amount uint))
    (let
        (
            (station (unwrap! (get-station station-id) ERR-STATION-NOT-FOUND))
        )
        ;; Verify broadcaster owns the station
        (asserts! (is-eq tx-sender (get broadcaster station)) ERR-NOT-AUTHORIZED)
        
        ;; Verify amount is valid
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        
        ;; Transfer additional stake
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        
        ;; Update station
        (map-set stations
            { station-id: station-id }
            (merge station {
                stake-amount: (+ (get stake-amount station) amount)
            })
        )
        
        ;; Update broadcaster stakes
        (match (get-broadcaster-stake tx-sender)
            stake-info (map-set broadcaster-stakes
                { broadcaster: tx-sender }
                (merge stake-info {
                    total-staked: (+ (get total-staked stake-info) amount)
                })
            )
            false
        )
        
        (ok true)
    )
)

;; Deactivate station
(define-public (deactivate-station (station-id uint))
    (let
        (
            (station (unwrap! (get-station station-id) ERR-STATION-NOT-FOUND))
        )
        ;; Verify broadcaster owns the station
        (asserts! (is-eq tx-sender (get broadcaster station)) ERR-NOT-AUTHORIZED)
        
        ;; Check if station is active
        (asserts! (get is-active station) ERR-BROADCAST-NOT-ACTIVE)
        
        ;; Update station
        (map-set stations
            { station-id: station-id }
            (merge station {
                is-active: false
            })
        )
        
        (ok true)
    )
)

;; Reactivate station
(define-public (reactivate-station (station-id uint))
    (let
        (
            (station (unwrap! (get-station station-id) ERR-STATION-NOT-FOUND))
        )
        ;; Verify broadcaster owns the station
        (asserts! (is-eq tx-sender (get broadcaster station)) ERR-NOT-AUTHORIZED)
        
        ;; Check if station is inactive
        (asserts! (not (get is-active station)) ERR-BROADCAST-NOT-ACTIVE)
        
        ;; Update station
        (map-set stations
            { station-id: station-id }
            (merge station {
                is-active: true
            })
        )
        
        (ok true)
    )
)
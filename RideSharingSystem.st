"============================================================"
"  Ride Sharing System - Smalltalk (GNU Smalltalk) Implementation"
"  Demonstrates Encapsulation, Inheritance, and Polymorphism"
"============================================================"

"============================================================"
" Base Class: Ride (Encapsulation + Inheritance base)"
"============================================================"
Object subclass: #Ride
    instanceVariableNames: 'rideID pickupLocation dropoffLocation distance'
    classVariableNames: ''
    poolDictionaries: ''
    category: 'RideSharingSystem'.

Ride >> initializeWithID: anID pickup: aPickup dropoff: aDropoff distance: aDist [
    "Initialize a ride with core attributes."
    rideID := anID.
    pickupLocation := aPickup.
    dropoffLocation := aDropoff.
    distance := aDist.
]

"Encapsulation: private instance variables accessed through getters"
Ride >> rideID [ ^rideID ]
Ride >> pickupLocation [ ^pickupLocation ]
Ride >> dropoffLocation [ ^dropoffLocation ]
Ride >> distance [ ^distance ]

Ride >> fare [
    "Subclasses override this method (Polymorphism)."
    self subclassResponsibility.
]

Ride >> rideType [
    "Subclasses override this method (Polymorphism)."
    self subclassResponsibility.
]

Ride >> rideDetails [
    "Display ride information. Calls fare polymorphically."
    Transcript show: '  [', self rideType, ']'; cr.
    Transcript show: '  Ride ID:          ', rideID printString; cr.
    Transcript show: '  Pickup Location:  ', pickupLocation; cr.
    Transcript show: '  Dropoff Location: ', dropoffLocation; cr.
    Transcript show: '  Distance:         ', (distance printString), ' miles'; cr.
    Transcript show: '  Fare:             $', ((self fare printString copyFrom: 1 to: ((self fare printString size) min: 6))); cr.
]

"============================================================"
" Derived Class: StandardRide (Inheritance + Polymorphism)"
"============================================================"
Ride subclass: #StandardRide
    instanceVariableNames: ''
    classVariableNames: ''
    poolDictionaries: ''
    category: 'RideSharingSystem'.

StandardRide class >> baseFare [ ^2.50 ]
StandardRide class >> perMileRate [ ^1.50 ]

StandardRide >> fare [
    "Override: Standard fare = base + rate * distance (Polymorphism)."
    ^StandardRide baseFare + (StandardRide perMileRate * distance).
]

StandardRide >> rideType [ ^'Standard' ]

StandardRide >> rideDetails [
    super rideDetails.
    Transcript show: '  Rate:             $', StandardRide perMileRate printString,
        '/mile + $', StandardRide baseFare printString, ' base'; cr.
]

"============================================================"
" Derived Class: PremiumRide (Inheritance + Polymorphism)"
"============================================================"
Ride subclass: #PremiumRide
    instanceVariableNames: ''
    classVariableNames: ''
    poolDictionaries: ''
    category: 'RideSharingSystem'.

PremiumRide class >> baseFare [ ^5.00 ]
PremiumRide class >> perMileRate [ ^3.00 ]
PremiumRide class >> luxurySurcharge [ ^2.00 ]

PremiumRide >> fare [
    "Override: Premium fare = base + rate * distance + surcharge (Polymorphism)."
    ^PremiumRide baseFare + (PremiumRide perMileRate * distance) + PremiumRide luxurySurcharge.
]

PremiumRide >> rideType [ ^'Premium' ]

PremiumRide >> rideDetails [
    super rideDetails.
    Transcript show: '  Rate:             $', PremiumRide perMileRate printString,
        '/mile + $', PremiumRide baseFare printString,
        ' base + $', PremiumRide luxurySurcharge printString, ' surcharge'; cr.
]

"============================================================"
" Derived Class: PoolRide (Inheritance + Polymorphism)"
"============================================================"
Ride subclass: #PoolRide
    instanceVariableNames: 'poolSize'
    classVariableNames: ''
    poolDictionaries: ''
    category: 'RideSharingSystem'.

PoolRide class >> baseFare [ ^1.50 ]
PoolRide class >> perMileRate [ ^0.90 ]

PoolRide >> initializeWithID: anID pickup: aPickup dropoff: aDropoff distance: aDist poolSize: aPoolSize [
    "Initialize a pool ride with pool size."
    self initializeWithID: anID pickup: aPickup dropoff: aDropoff distance: aDist.
    poolSize := aPoolSize.
]

PoolRide >> poolSize [ ^poolSize ]

PoolRide >> fare [
    "Override: Pool fare = (base + rate * distance) / poolSize (Polymorphism)."
    | totalFare |
    totalFare := PoolRide baseFare + (PoolRide perMileRate * distance).
    ^totalFare / poolSize.
]

PoolRide >> rideType [ ^'Pool' ]

PoolRide >> rideDetails [
    super rideDetails.
    Transcript show: '  Pool Size:        ', poolSize printString, ' riders'; cr.
    Transcript show: '  Rate:             $', PoolRide perMileRate printString,
        '/mile + $', PoolRide baseFare printString,
        ' base (split ', poolSize printString, ' ways)'; cr.
]

"============================================================"
" Driver Class (Encapsulation)"
"============================================================"
Object subclass: #Driver
    instanceVariableNames: 'driverID name rating assignedRides'
    classVariableNames: ''
    poolDictionaries: ''
    category: 'RideSharingSystem'.

Driver >> initializeWithID: anID name: aName rating: aRating [
    "Initialize driver. assignedRides is private (Encapsulation)."
    driverID := anID.
    name := aName.
    rating := aRating.
    assignedRides := OrderedCollection new.
]

"Encapsulation: getters for controlled access"
Driver >> driverID [ ^driverID ]
Driver >> name [ ^name ]
Driver >> rating [ ^rating ]
Driver >> totalRides [ ^assignedRides size ]

Driver >> addRide: aRide [
    "Controlled method to modify private assignedRides (Encapsulation)."
    assignedRides add: aRide.
    Transcript show: '  Ride #', aRide rideID printString,
        ' (', aRide rideType, ') assigned to driver ', name, '.'; cr.
]

Driver >> getDriverInfo [
    | totalEarnings |
    Transcript show: '====================================='; cr.
    Transcript show: '  Driver Information'; cr.
    Transcript show: '====================================='; cr.
    Transcript show: '  Driver ID:   ', driverID printString; cr.
    Transcript show: '  Name:        ', name; cr.
    Transcript show: '  Rating:      ', rating printString, ' / 5.0'; cr.
    Transcript show: '  Total Rides: ', assignedRides size printString; cr.

    assignedRides isEmpty ifFalse: [
        totalEarnings := 0.
        Transcript cr.
        Transcript show: '  --- Assigned Rides ---'; cr.
        assignedRides do: [ :ride |
            ride rideDetails.   "Polymorphic call"
            totalEarnings := totalEarnings + ride fare.
            Transcript show: '  ---'; cr.
        ].
        Transcript show: '  Total Earnings: $', (totalEarnings printString copyFrom: 1 to: ((totalEarnings printString size) min: 6)); cr.
    ].
    Transcript show: '====================================='; cr.
]

"============================================================"
" Rider Class (Encapsulation)"
"============================================================"
Object subclass: #Rider
    instanceVariableNames: 'riderID name requestedRides'
    classVariableNames: ''
    poolDictionaries: ''
    category: 'RideSharingSystem'.

Rider >> initializeWithID: anID name: aName [
    "Initialize rider. requestedRides is private (Encapsulation)."
    riderID := anID.
    name := aName.
    requestedRides := OrderedCollection new.
]

"Encapsulation: getters for controlled access"
Rider >> riderID [ ^riderID ]
Rider >> name [ ^name ]

Rider >> requestRide: aRide [
    "Controlled method to modify private requestedRides (Encapsulation)."
    requestedRides add: aRide.
    Transcript show: '  Rider ', name, ' requested Ride #', aRide rideID printString,
        ' (', aRide rideType, ').'; cr.
]

Rider >> viewRides [
    | totalSpent |
    Transcript show: '====================================='; cr.
    Transcript show: '  Ride History for ', name; cr.
    Transcript show: '====================================='; cr.
    Transcript show: '  Rider ID:         ', riderID printString; cr.
    Transcript show: '  Total Rides:      ', requestedRides size printString; cr.

    requestedRides isEmpty ifFalse: [
        totalSpent := 0.
        Transcript cr.
        Transcript show: '  --- Requested Rides ---'; cr.
        requestedRides do: [ :ride |
            ride rideDetails.   "Polymorphic call"
            totalSpent := totalSpent + ride fare.
            Transcript show: '  ---'; cr.
        ].
        Transcript show: '  Total Spent: $', (totalSpent printString copyFrom: 1 to: ((totalSpent printString size) min: 6)); cr.
    ].
    Transcript show: '====================================='; cr.
]

"============================================================"
" Main: System Demonstration"
"============================================================"
| ride1 ride2 ride3 ride4 ride5 allRides driver1 rider1 |

Transcript show: '======================================================'; cr.
Transcript show: '     RIDE SHARING SYSTEM - Smalltalk Implementation'; cr.
Transcript show: '======================================================'; cr.
Transcript cr.

"1. Create rides of different types"
Transcript show: '--- Creating Rides ---'; cr.
ride1 := StandardRide new initializeWithID: 101 pickup: 'Downtown' dropoff: 'Airport' distance: 12.5.
ride2 := PremiumRide new initializeWithID: 102 pickup: 'Hotel Grand' dropoff: 'Convention Center' distance: 5.0.
ride3 := PoolRide new initializeWithID: 103 pickup: 'University' dropoff: 'Mall' distance: 8.0 poolSize: 3.
ride4 := StandardRide new initializeWithID: 104 pickup: 'Library' dropoff: 'Train Station' distance: 3.2.
ride5 := PremiumRide new initializeWithID: 105 pickup: 'Office Park' dropoff: 'Restaurant Row' distance: 6.7.
Transcript show: '  5 rides created successfully.'; cr.
Transcript cr.

"2. Demonstrate Polymorphism with a collection of rides"
Transcript show: '--- Polymorphic Fare Calculation ---'; cr.
Transcript show: '  Storing rides of different types in a single collection'; cr.
Transcript show: '  and calling fare and rideDetails polymorphically:'; cr.
Transcript cr.

allRides := OrderedCollection new.
allRides add: ride1; add: ride2; add: ride3; add: ride4; add: ride5.

allRides do: [ :ride |
    ride rideDetails.   "Polymorphic dispatch"
    Transcript cr.
].

"3. Create Driver and assign rides"
Transcript show: '--- Driver Operations ---'; cr.
driver1 := Driver new initializeWithID: 201 name: 'Alice Johnson' rating: 4.8.
driver1 addRide: ride1.
driver1 addRide: ride2.
driver1 addRide: ride3.
Transcript cr.
driver1 getDriverInfo.
Transcript cr.

"4. Create Rider and request rides"
Transcript show: '--- Rider Operations ---'; cr.
rider1 := Rider new initializeWithID: 301 name: 'Bob Smith'.
rider1 requestRide: ride1.
rider1 requestRide: ride4.
rider1 requestRide: ride5.
Transcript cr.
rider1 viewRides.
Transcript cr.

"5. Summary: polymorphic fare comparison"
Transcript show: '--- Fare Comparison Summary ---'; cr.
Transcript show: 'Ride ID   Type        Distance  Fare'; cr.
Transcript show: '------------------------------------------'; cr.
allRides do: [ :ride |
    Transcript show: ride rideID printString, '       ',
        ride rideType, '     ',
        ride distance printString, ' mi    $',
        (ride fare printString copyFrom: 1 to: ((ride fare printString size) min: 6)); cr.
].
Transcript cr.
Transcript show: '======================================================'; cr.
Transcript show: '     System demonstration complete.'; cr.
Transcript show: '======================================================'; cr.

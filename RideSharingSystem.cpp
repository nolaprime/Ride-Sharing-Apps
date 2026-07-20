// RideSharingSystem.cpp
// Ride Sharing System - C++ Implementation
// Demonstrates Encapsulation, Inheritance, and Polymorphism

#include <iostream>
#include <string>
#include <vector>
#include <iomanip>
#include <memory>

using namespace std;

// ============================================================
// Base Class: Ride (Encapsulation + Inheritance base)
// ============================================================
class Ride {
protected:
    int rideID;
    string pickupLocation;
    string dropoffLocation;
    double distance; // in miles

public:
    Ride(int id, const string& pickup, const string& dropoff, double dist)
        : rideID(id), pickupLocation(pickup), dropoffLocation(dropoff), distance(dist) {}

    virtual ~Ride() {}

    // Pure virtual method for polymorphic fare calculation
    virtual double fare() const = 0;

    // Virtual method for polymorphic ride details display
    virtual void rideDetails() const {
        cout << "  Ride ID:          " << rideID << endl;
        cout << "  Pickup Location:  " << pickupLocation << endl;
        cout << "  Dropoff Location: " << dropoffLocation << endl;
        cout << "  Distance:         " << fixed << setprecision(1) << distance << " miles" << endl;
        cout << "  Fare:             $" << fixed << setprecision(2) << fare() << endl;
    }

    // Getters (encapsulation)
    int getRideID() const { return rideID; }
    string getPickupLocation() const { return pickupLocation; }
    string getDropoffLocation() const { return dropoffLocation; }
    double getDistance() const { return distance; }

    // Virtual method to get ride type name
    virtual string getRideType() const = 0;
};

// ============================================================
// Derived Class: StandardRide (Inheritance + Polymorphism)
// ============================================================
class StandardRide : public Ride {
private:
    static constexpr double BASE_FARE = 2.50;
    static constexpr double PER_MILE_RATE = 1.50;

public:
    StandardRide(int id, const string& pickup, const string& dropoff, double dist)
        : Ride(id, pickup, dropoff, dist) {}

    // Overridden fare calculation (Polymorphism)
    double fare() const override {
        return BASE_FARE + (PER_MILE_RATE * distance);
    }

    void rideDetails() const override {
        cout << "  [Standard Ride]" << endl;
        Ride::rideDetails();
        cout << "  Rate:             $" << PER_MILE_RATE << "/mile + $"
             << BASE_FARE << " base" << endl;
    }

    string getRideType() const override { return "Standard"; }
};

// ============================================================
// Derived Class: PremiumRide (Inheritance + Polymorphism)
// ============================================================
class PremiumRide : public Ride {
private:
    static constexpr double BASE_FARE = 5.00;
    static constexpr double PER_MILE_RATE = 3.00;
    static constexpr double LUXURY_SURCHARGE = 2.00;

public:
    PremiumRide(int id, const string& pickup, const string& dropoff, double dist)
        : Ride(id, pickup, dropoff, dist) {}

    // Overridden fare calculation (Polymorphism)
    double fare() const override {
        return BASE_FARE + (PER_MILE_RATE * distance) + LUXURY_SURCHARGE;
    }

    void rideDetails() const override {
        cout << "  [Premium Ride]" << endl;
        Ride::rideDetails();
        cout << "  Rate:             $" << PER_MILE_RATE << "/mile + $"
             << BASE_FARE << " base + $" << LUXURY_SURCHARGE << " surcharge" << endl;
    }

    string getRideType() const override { return "Premium"; }
};

// ============================================================
// Derived Class: PoolRide (Inheritance + Polymorphism)
// ============================================================
class PoolRide : public Ride {
private:
    static constexpr double BASE_FARE = 1.50;
    static constexpr double PER_MILE_RATE = 0.90;
    int poolSize; // number of riders sharing

public:
    PoolRide(int id, const string& pickup, const string& dropoff, double dist, int pool = 2)
        : Ride(id, pickup, dropoff, dist), poolSize(pool) {}

    // Overridden fare calculation, split among pool riders (Polymorphism)
    double fare() const override {
        double totalFare = BASE_FARE + (PER_MILE_RATE * distance);
        return totalFare / poolSize;
    }

    void rideDetails() const override {
        cout << "  [Pool Ride]" << endl;
        Ride::rideDetails();
        cout << "  Pool Size:        " << poolSize << " riders" << endl;
        cout << "  Rate:             $" << PER_MILE_RATE << "/mile + $"
             << BASE_FARE << " base (split " << poolSize << " ways)" << endl;
    }

    string getRideType() const override { return "Pool"; }
};

// ============================================================
// Driver Class (Encapsulation)
// ============================================================
class Driver {
private:
    int driverID;
    string name;
    double rating;
    vector<shared_ptr<Ride>> assignedRides; // Encapsulated: private access

public:
    Driver(int id, const string& driverName, double driverRating)
        : driverID(id), name(driverName), rating(driverRating) {}

    // Controlled access to private assignedRides (Encapsulation)
    void addRide(shared_ptr<Ride> ride) {
        assignedRides.push_back(ride);
        cout << "  Ride #" << ride->getRideID() << " (" << ride->getRideType()
             << ") assigned to driver " << name << "." << endl;
    }

    void getDriverInfo() const {
        cout << "=====================================" << endl;
        cout << "  Driver Information" << endl;
        cout << "=====================================" << endl;
        cout << "  Driver ID:   " << driverID << endl;
        cout << "  Name:        " << name << endl;
        cout << "  Rating:      " << fixed << setprecision(1) << rating << " / 5.0" << endl;
        cout << "  Total Rides: " << assignedRides.size() << endl;

        if (!assignedRides.empty()) {
            double totalEarnings = 0.0;
            cout << "\n  --- Assigned Rides ---" << endl;
            for (const auto& ride : assignedRides) {
                ride->rideDetails();
                totalEarnings += ride->fare();
                cout << "  ---" << endl;
            }
            cout << "  Total Earnings: $" << fixed << setprecision(2)
                 << totalEarnings << endl;
        }
        cout << "=====================================" << endl;
    }

    // Getters
    int getDriverID() const { return driverID; }
    string getName() const { return name; }
    double getRating() const { return rating; }
    int getTotalRides() const { return assignedRides.size(); }
};

// ============================================================
// Rider Class (Encapsulation)
// ============================================================
class Rider {
private:
    int riderID;
    string name;
    vector<shared_ptr<Ride>> requestedRides; // Encapsulated: private access

public:
    Rider(int id, const string& riderName)
        : riderID(id), name(riderName) {}

    // Controlled access to private requestedRides (Encapsulation)
    void requestRide(shared_ptr<Ride> ride) {
        requestedRides.push_back(ride);
        cout << "  Rider " << name << " requested Ride #" << ride->getRideID()
             << " (" << ride->getRideType() << ")." << endl;
    }

    void viewRides() const {
        cout << "=====================================" << endl;
        cout << "  Ride History for " << name << endl;
        cout << "=====================================" << endl;
        cout << "  Rider ID:         " << riderID << endl;
        cout << "  Total Rides:      " << requestedRides.size() << endl;

        if (!requestedRides.empty()) {
            double totalSpent = 0.0;
            cout << "\n  --- Requested Rides ---" << endl;
            for (const auto& ride : requestedRides) {
                ride->rideDetails();
                totalSpent += ride->fare();
                cout << "  ---" << endl;
            }
            cout << "  Total Spent: $" << fixed << setprecision(2)
                 << totalSpent << endl;
        }
        cout << "=====================================" << endl;
    }

    // Getters
    int getRiderID() const { return riderID; }
    string getName() const { return name; }
};

// ============================================================
// Main: System Demonstration
// ============================================================
int main() {
    cout << "======================================================" << endl;
    cout << "     RIDE SHARING SYSTEM - C++ Implementation" << endl;
    cout << "======================================================" << endl;
    cout << endl;

    // ---------------------------------------------------------
    // 1. Create rides of different types
    // ---------------------------------------------------------
    cout << "--- Creating Rides ---" << endl;
    auto ride1 = make_shared<StandardRide>(101, "Downtown", "Airport", 12.5);
    auto ride2 = make_shared<PremiumRide>(102, "Hotel Grand", "Convention Center", 5.0);
    auto ride3 = make_shared<PoolRide>(103, "University", "Mall", 8.0, 3);
    auto ride4 = make_shared<StandardRide>(104, "Library", "Train Station", 3.2);
    auto ride5 = make_shared<PremiumRide>(105, "Office Park", "Restaurant Row", 6.7);
    cout << "  5 rides created successfully." << endl;
    cout << endl;

    // ---------------------------------------------------------
    // 2. Demonstrate Polymorphism with a list of rides
    // ---------------------------------------------------------
    cout << "--- Polymorphic Fare Calculation ---" << endl;
    cout << "  Storing rides of different types in a single vector" << endl;
    cout << "  and calling fare() and rideDetails() polymorphically:" << endl;
    cout << endl;

    vector<shared_ptr<Ride>> allRides = {ride1, ride2, ride3, ride4, ride5};

    for (const auto& ride : allRides) {
        ride->rideDetails();  // Polymorphic call
        cout << endl;
    }

    // ---------------------------------------------------------
    // 3. Create Driver and assign rides
    // ---------------------------------------------------------
    cout << "--- Driver Operations ---" << endl;
    Driver driver1(201, "Alice Johnson", 4.8);
    driver1.addRide(ride1);
    driver1.addRide(ride2);
    driver1.addRide(ride3);
    cout << endl;
    driver1.getDriverInfo();
    cout << endl;

    // ---------------------------------------------------------
    // 4. Create Rider and request rides
    // ---------------------------------------------------------
    cout << "--- Rider Operations ---" << endl;
    Rider rider1(301, "Bob Smith");
    rider1.requestRide(ride1);
    rider1.requestRide(ride4);
    rider1.requestRide(ride5);
    cout << endl;
    rider1.viewRides();
    cout << endl;

    // ---------------------------------------------------------
    // 5. Summary: polymorphic fare comparison
    // ---------------------------------------------------------
    cout << "--- Fare Comparison Summary ---" << endl;
    cout << left << setw(10) << "Ride ID"
         << setw(12) << "Type"
         << setw(10) << "Distance"
         << setw(10) << "Fare" << endl;
    cout << string(42, '-') << endl;
    for (const auto& ride : allRides) {
        cout << left << setw(10) << ride->getRideID()
             << setw(12) << ride->getRideType()
             << setw(10) << (to_string((int)ride->getDistance()) + " mi")
             << "$" << fixed << setprecision(2) << ride->fare() << endl;
    }
    cout << endl;
    cout << "======================================================" << endl;
    cout << "     System demonstration complete." << endl;
    cout << "======================================================" << endl;

    return 0;
}

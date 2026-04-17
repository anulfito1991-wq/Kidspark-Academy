//
//  AppConstants.swift
//  KidSpark Academy
//

enum AppConstants {

    // MARK: - StoreKit Product IDs
    enum ProductID {
        static let personalMonthly  = "com.kidspark.academy.personal.monthly"
        static let personalAnnual   = "com.kidspark.academy.personal.annual"
        static let familyMonthly    = "com.kidspark.academy.family.monthly"
        static let familyAnnual     = "com.kidspark.academy.family.annual"
    }

    // MARK: - App
    enum App {
        static let name             = "KidSpark Academy"
        static let mascotName       = "Sparky"
        static let trialDays        = 7
        static let minAge           = 4
        static let maxAge           = 13
    }

    // MARK: - Spark Shop Costs
    enum SparkCost {
        static let costumeItem      = 50
        static let backgroundTheme  = 75
        static let nameColor        = 30
        static let hintToken        = 20
    }
}

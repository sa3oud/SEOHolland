//
//  User.swift
//  SEO Master
//
//  User data model
//

import Foundation

struct User: Identifiable, Codable {
    let id: String
    let email: String
    let name: String
    let businessName: String
    let businessType: String
    let isAdmin: Bool
    let subscription: String
    let joinedDate: Date
    
    var displayName: String {
        name.isEmpty ? email : name
    }
    
    var initials: String {
        let components = name.split(separator: " ")
        if components.count >= 2 {
            return String(components[0].prefix(1) + components[1].prefix(1)).uppercased()
        } else if let first = components.first {
            return String(first.prefix(1)).uppercased()
        }
        return "U"
    }
}

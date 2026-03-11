//
//  Activity.swift
//  SEO Master
//
//  Activity data model for dashboard
//

import Foundation
import SwiftUI

struct Activity: Identifiable {
    let id: String
    let title: String
    let description: String
    let icon: String
    let color: Color
    let time: String
}

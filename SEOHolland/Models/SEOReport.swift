//
//  SEOReport.swift
//  SEO Master
//
//  SEO Report data model
//

import Foundation

struct SEOReport: Identifiable {
    let id = UUID()
    let title: String
    let date: Date
    let type: ReportType
    let summary: String
    let pdfUrl: String?
    
    enum ReportType: String {
        case monthly = "Monthly Report"
        case audit = "SEO Audit"
        case competitor = "Competitor Analysis"
        case custom = "Custom Report"
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

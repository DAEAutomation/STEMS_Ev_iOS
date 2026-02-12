//
//  PlansModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/2/10.
//

struct EvPlan: Codable {
    var result: Bool?
    var message: String?
    var data: PlanData?
}

struct PlanData: Codable {
    var plan: PlanInfo?
}

struct PlanInfo: Codable {
    var id: Int?
    var name: String?
    var level: Int?
    var price: String?
}



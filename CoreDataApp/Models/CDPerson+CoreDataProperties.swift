//
//  CDPerson+CoreDataProperties.swift
//  CoreDataApp
//
//  Created by Ruiqing CHEN on 11/04/2025.
//
//

import Foundation
import CoreData


extension CDPerson {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CDPerson> {
        return NSFetchRequest<CDPerson>(entityName: "CDPerson")
    }

    @NSManaged public var email: String?
    @NSManaged public var image: String?
    @NSManaged public var name: String?
    @NSManaged public var phone: String?
    @NSManaged public var url: String?
    @NSManaged public var group: String?
    @NSManaged public var quote: String?
    @NSManaged public var bio: String?
    @NSManaged public var isFavorite: Bool
    @NSManaged public var isBlocked: Bool
    
}

extension CDPerson : Identifiable {

}

//
//  XMLPeopleParser.swift
//  CoreDataApp
//
//  Created by Ruiqing CHEN on 11/04/2025.
//

import Foundation
import CoreData
class XMLPeopleParser: NSObject, XMLParserDelegate {
    // CoreData上下文
    private let context: NSManagedObjectContext
    private var currentElement = ""
    private var currentName: String = ""
    private var currentPhone: String = ""
    private var currentEmail: String = ""
    private var currentURL: String = ""
    private var currentImage: String = ""
    private var currentGroup: String = ""
    private var currentQuote: String = ""
    private var currentBio: String = ""
    private var foundCharacters = ""
    init(context: NSManagedObjectContext) {
        self.context = context
        super.init()
    }
    func parseXMLFile(at url: URL) {
        if let parser = XMLParser(contentsOf: url) {
            parser.delegate = self
            parser.parse()
        }
    }
    func parseXMLData(_ data: Data) {
        let parser = XMLParser(data: data)
        parser.delegate = self
        parser.parse()}
    // MARK: - XMLParserDelegate
    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String] = [:]) {
        currentElement = elementName
        if elementName == "people" {
            currentGroup = "" 
        }
        foundCharacters = ""
    }
        
    func parser(_ parser: XMLParser, foundCharacters string: String) {
        foundCharacters += string
    }
        
    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        let trimmedString = foundCharacters.trimmingCharacters(in: .whitespacesAndNewlines)
        switch elementName {
        case "name":
            currentName = trimmedString
        case "phone":
            currentPhone = trimmedString
        case "email":
            currentEmail = trimmedString
        case "url":
            currentURL = trimmedString
        case "image":
            currentImage = trimmedString
        case "group":
            currentGroup = trimmedString
        case "quote":
            currentQuote = trimmedString
        case "bio":
            currentBio = trimmedString
        case "person":
            if !personExists(name: currentName, phone: currentPhone) {
                let person = CDPerson(context: context)
                person.name = currentName
                person.phone = currentPhone
                person.email = currentEmail
                person.url = currentURL
                person.image = currentImage
                person.group = currentGroup
                person.quote = currentQuote
                person.bio = currentBio
            }
        default:break
        }
    }
    private func personExists(name: String, phone: String) -> Bool {
        let fetchRequest: NSFetchRequest<CDPerson> = CDPerson.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "name == %@ AND phone == %@", name, phone)
        fetchRequest.fetchLimit = 1
        do {
            let count = try context.count(for: fetchRequest)
            return count > 0
        } catch {
            print("检查记录是否存在失败: \(error)")
            return false
        }
    }
    func parser(_ parser: XMLParser, parseErrorOccurred parseError: Error) {
        print("XML解析错误: \(parseError)")
    }
}

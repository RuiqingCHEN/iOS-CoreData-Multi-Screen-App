//
//  PersonOverviewViewController.swift
//  CoreDataApp
//
//  Created by Ruiqing CHEN on 11/04/2025.
//

import UIKit
import CoreData
class PersonOverviewViewController:
    UIViewController,
    UIPickerViewDelegate,
    UIPickerViewDataSource{
    //MARK: - model data
    var people: [CDPerson] = []
    var currentIndex: Int = 0
    var cdPerson: CDPerson?
    // MARK: - Core Data
    let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    //MARK: - picker protocol methods
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return people.count
    }
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return people[row].name
    }
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        currentIndex = row
        cdPerson = people[row]
        updatePersonDisplay()
        updateButtonAppearance()
    }
    func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView {
        let label = UILabel()
        label.textAlignment = .center
        label.text = people[row].name
        label.textAlignment = .center
        label.textColor = UIColor(red: 255, green: 255, blue: 255, alpha: 1)
        label.font = UIFont.systemFont(ofSize: 25, weight: .medium)
        return label
    }

    //MARK: -Outlets
    @IBOutlet weak var personImageView: UIImageView!
    @IBOutlet weak var personLabel: UILabel!
    @IBOutlet weak var personPicker: UIPickerView!
    @IBOutlet weak var favoriteButton: UIBarButtonItem!
    @IBOutlet weak var blockButton: UIBarButtonItem!
    @IBAction func toggleFavorite(_ sender: Any) {
        guard let person = cdPerson else { return }
        person.isFavorite = !person.isFavorite
        do {
            try context.save()
        } catch {
            print("无法保存收藏状态: \(error)")
        }
        updateButtonAppearance()
    }
    @IBAction func toggleBlock(_ sender: Any) {
        guard let person = cdPerson else { return }
        person.isBlocked = !person.isBlocked
        do {
            try context.save()
        } catch {
            print("无法保存拉黑状态: \(error)")
        }
        updateButtonAppearance()
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        loadPeopleData()
        if people.isEmpty {
            loadPeopleData()
        }
        // setup the protocols for the picker
        personPicker.delegate = self
        personPicker.dataSource = self
        if !people.isEmpty && currentIndex < people.count {
            cdPerson = people[currentIndex]
            personPicker.selectRow(currentIndex, inComponent: 0, animated: false)
            updatePersonDisplay()
            updateButtonAppearance()
        }
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Reload the data from Core Data
        loadPeopleData()
        // If we have a current person, update the display
        if let currentPerson = cdPerson {
            // Find the index of this person in the updated array
            if let index = people.firstIndex(where: { $0.objectID == currentPerson.objectID }) {
                currentIndex = index
                cdPerson = people[currentIndex]
                personPicker.selectRow(currentIndex, inComponent: 0, animated: false)
                updatePersonDisplay()
                updateButtonAppearance()
            }
        }
    }
    // MARK: - favorite&block outlets
    func updateButtonAppearance() {
        guard let person = cdPerson else { return }
        if person.isFavorite {
            favoriteButton.title = "Favorited"
            favoriteButton.tintColor = .systemYellow
        } else {
            favoriteButton.title = "Favorite"
            favoriteButton.tintColor = .systemBlue
        }
        if person.isBlocked {
            blockButton.title = "Blocked"
            blockButton.tintColor = .systemRed
        } else {
            blockButton.title = "Block"
            blockButton.tintColor = .systemBlue
        }
    }
    // MARK: - update Person
    func updatePersonDisplay() {
        guard let person = cdPerson, !people.isEmpty else { return }
        personLabel.text = person.name
        if let imageName = person.image {
            let docPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0] as NSString
            let imagePath = docPath.appendingPathComponent(imageName)
            personImageView.image = UIImage(contentsOfFile: imagePath)
        } else {
            personImageView.image = UIImage(systemName: "person.circle")
        }
    }
    // MARK: - load data
    func loadPeopleData() {
        let request = NSFetchRequest<NSFetchRequestResult>(entityName: "CDPerson")
        let sorter = NSSortDescriptor(key: "name", ascending: true)
        request.sortDescriptors = [sorter]
        do {
            people = try context.fetch(request) as! [CDPerson]
        } catch {
            print("无法从CoreData加载数据: \(error)")
        }
    }
    
    // MARK: - Navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "segue4" {
            if let destination = segue.destination as? DetailsViewController {
                destination.cdPerson = cdPerson
            }
        } else if segue.identifier == "segue5" {
            if let tabBarController = segue.destination as? UITabBarController {
                for viewController in tabBarController.viewControllers ?? [] {
                    if let webVC = viewController as? WebViewController {
                        if let personURL = cdPerson?.url, !personURL.isEmpty {
                            webVC.urlData = personURL
                        } else if let personName = cdPerson?.name {
                            let wikiURL = "https://arcane.fandom.com/wiki/\(personName.replacingOccurrences(of: " ", with: "_"))"
                            webVC.urlData = wikiURL
                        }
                    }
                    if let bioVC = viewController as? BiographyViewController {
                        bioVC.cdPerson = cdPerson
                    }
                }
            }
        }
    }
}

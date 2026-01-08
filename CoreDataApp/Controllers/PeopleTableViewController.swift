//
//  PeopleTableViewController.swift
//  CoreDataApp
//
//  Created by Ruiqing CHEN on 10/03/2025.
//

import UIKit
import CoreData

class PeopleTableViewController: UITableViewController, NSFetchedResultsControllerDelegate, UISearchBarDelegate {
    // MARK: - model data
    @IBOutlet weak var bgImageView: UIImageView!
    @IBOutlet weak var pageControl: UIPageControl!
    @IBOutlet weak var editBarButton: UIBarButtonItem!
    private let searchController = UISearchController(searchResultsController: nil)
    let bgImageNames = ["bg1.jpeg", "bg2.jpeg"]
    var currentIndex = 0
    var timer: Timer?
    // MARK: - core data
    let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    var entity : NSEntityDescription!
    var cdPerson : CDPerson!
    var frc : NSFetchedResultsController<NSFetchRequestResult>!
    func makeRequest(searchText: String? = nil) -> NSFetchRequest<NSFetchRequestResult> {
        let request = NSFetchRequest<NSFetchRequestResult>(entityName: "CDPerson")
        let sorter1 = NSSortDescriptor(key: "group", ascending: true)
        let sorter2 = NSSortDescriptor(key: "name", ascending: true)
        request.sortDescriptors = [sorter1, sorter2]
        if let searchText = searchText, !searchText.isEmpty {
                request.predicate = NSPredicate(format: "name CONTAINS[cd] %@", searchText)
        }
        return request
    }
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<any NSFetchRequestResult>) {
        tableView.reloadData()
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "People"
        importPeopleFromXML()
        // make frc, delegate it and fetch data
        frc = NSFetchedResultsController(fetchRequest: makeRequest(), managedObjectContext: context, sectionNameKeyPath: "group", cacheName: nil)
        frc.delegate = self
        do {
            try frc.performFetch()
        }
        catch {
            print("CD FRC cannot fetch")
        }
        // search bar
        searchController.searchBar.delegate = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search"
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        searchController.searchBar.showsCancelButton = true
        searchController.searchBar.searchTextField.clearButtonMode = .whileEditing
        setupPageControl()
        updateImage()
        startAutoScroll()
        
    }
    func importPeopleFromXML() {
        let xmlURL = Bundle.main.url(forResource: "members", withExtension: "xml")
        let parser = XMLPeopleParser(context: self.context)
        parser.parseXMLFile(at: xmlURL!)
        do {
            try context.save()
        } catch {
            print("保存导入的XML数据失败: \(error)")
        }
    }
    // MARK: - Table view data source
    override func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return frc.sections!.count
    }
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return frc.sections?[section].name
    }
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
        return frc.sections![section].numberOfObjects
    }
    func getImage(name:String) -> UIImage {
        let docPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0] as NSString
        let imagePath = docPath.appendingPathComponent(name)
        let fileManager = FileManager.default
        if !fileManager.fileExists(atPath: imagePath) {
            if let bundleURL = Bundle.main.url(forResource: name, withExtension: nil) {
                do {
                    try fileManager.copyItem(atPath: bundleURL.path, toPath: imagePath)
                } catch {
                    print("复制图片失败: \(error)")
                }
            } else {
                print("bundle 中找不到图片 \(name)")
            }
        }
        if let image = UIImage(contentsOfFile: imagePath) {
            return image
        }
        return UIImage(systemName: "person.circle") ?? UIImage()
    }
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
            cdPerson = frc.object(at: indexPath) as? CDPerson
        
        // 设置数据
        cell.textLabel?.text = cdPerson.name
        cell.detailTextLabel?.text = cdPerson.phone
        cell.imageView?.image = getImage(name: cdPerson.image!)
        
        // 在设置约束前移除旧的约束
        cell.contentView.subviews.forEach { view in
            view.translatesAutoresizingMaskIntoConstraints = true
        }
        
        if let imageView = cell.imageView {
            let size: CGFloat = 50
            imageView.translatesAutoresizingMaskIntoConstraints = false
            
            // 移除现有约束
            NSLayoutConstraint.deactivate(cell.contentView.constraints.filter { constraint in
                constraint.firstItem as? UIView == imageView || constraint.secondItem as? UIView == imageView
            })
            
            // 根据编辑模式调整约束
            let leadingConstant: CGFloat = tableView.isEditing ? 0 : 15
            
            NSLayoutConstraint.activate([
                imageView.widthAnchor.constraint(equalToConstant: size),
                imageView.heightAnchor.constraint(equalToConstant: size),
                imageView.centerYAnchor.constraint(equalTo: cell.contentView.centerYAnchor),
                imageView.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: leadingConstant),
            ])
            
            imageView.layer.cornerRadius = size / 2
            imageView.layer.masksToBounds = true
            imageView.contentMode = .scaleAspectFill
        }
        
        if let textLabel = cell.textLabel {
            textLabel.translatesAutoresizingMaskIntoConstraints = false
            
            // 移除现有约束
            NSLayoutConstraint.deactivate(cell.contentView.constraints.filter { constraint in
                constraint.firstItem as? UIView == textLabel || constraint.secondItem as? UIView == textLabel
            })
            
            NSLayoutConstraint.activate([
                textLabel.leadingAnchor.constraint(equalTo: cell.imageView!.trailingAnchor, constant: 15),
                textLabel.centerYAnchor.constraint(equalTo: cell.contentView.centerYAnchor)
            ])
        }
        
        return cell
    }
    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 70
    }
    // Override to support conditional editing of the table view.
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the specified item to be editable.
        return true
    }
    // MARK: - Delete
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            // get cdPerson from frc and delete it
            cdPerson = frc.object(at: indexPath) as? CDPerson
            context.delete(cdPerson)
            // save the context and reload table
            do{
                try context.save()
            }catch{
                print("CD Context cannot save")
            }
            tableView.reloadData()
        }
    }
    // MARK: - Edit
    override func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let editAction = UIContextualAction(style: .normal, title: "Edit") { [weak self] (_, _, completion) in
            guard let self = self else { return }
            self.performSegue(withIdentifier: "segue2", sender: indexPath)
            completion(true)
        }
        editAction.backgroundColor = .systemBlue
        return UISwipeActionsConfiguration(actions: [editAction])
    }
    // MARK: - Edit Mode
    @IBAction func editButtonTapped(_ sender: UIBarButtonItem) {
        tableView.setEditing(!tableView.isEditing, animated: true)
    }
    // MARK: - UISearchBarDelegate
    func searchBarShouldBeginEditing(_ searchBar: UISearchBar) -> Bool {
        searchBar.showsCancelButton = true
        return true
    }
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        frc = NSFetchedResultsController(fetchRequest: makeRequest(searchText: searchText), managedObjectContext: context, sectionNameKeyPath: "group", cacheName: nil)
        frc.delegate = self
        do {
            try frc.performFetch()
            tableView.reloadData()
        } catch {
            print("CD FRC cannot fetch during search: \(error)")
        }
    }
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = ""
        searchBar.showsCancelButton = false
        searchBar.resignFirstResponder()
        frc = NSFetchedResultsController(fetchRequest: makeRequest(), managedObjectContext: context, sectionNameKeyPath: "group", cacheName: nil)
        frc.delegate = self
        do {
            try frc.performFetch()
            tableView.reloadData()
        } catch {
            print("CD FRC cannot fetch after cancel: \(error)")
        }
    }
    // MARK: - UIPageControl
    func setupPageControl() {
        pageControl.numberOfPages = bgImageNames.count
        pageControl.currentPage = 0
        pageControl.addTarget(self, action: #selector(pageControlTapped), for: .valueChanged)
    }
    func updateImage() {
        UIView.transition(with: bgImageView, duration: 0.5, options: .transitionCrossDissolve, animations: {
                    self.bgImageView.image = UIImage(named: self.bgImageNames[self.currentIndex])
                }, completion: nil)
        pageControl.currentPage = currentIndex
    }
    @objc func pageControlTapped() {
        currentIndex = pageControl.currentPage
        updateImage()
        resetTimer()
    }
    func startAutoScroll() {
        timer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) {[weak self] _ in
            guard let self = self else { return }
            self.currentIndex = (self.currentIndex + 1) % self.bgImageNames.count
            self.updateImage()
            
        }
    }
    func resetTimer() {
        timer?.invalidate()
        startAutoScroll()
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        timer?.invalidate()
    }
    // MARK: - Navigation
    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "segue1" {
            if let destinationVC = segue.destination as? PersonOverviewViewController {
                if let indexPath = tableView.indexPathForSelectedRow {
                    let selectedPerson = frc.object(at: indexPath) as! CDPerson
                    let request = NSFetchRequest<NSFetchRequestResult>(entityName: "CDPerson")
                    let sorter = NSSortDescriptor(key: "name", ascending: true)
                    request.sortDescriptors = [sorter]
                    do {
                        let allPeople = try context.fetch(request) as! [CDPerson]
                        destinationVC.people = allPeople
                        if let index = allPeople.firstIndex(where: { $0.name == selectedPerson.name }) {
                            destinationVC.currentIndex = index
                        }
                    } catch {
                        print("无法获取数据: \(error)")
                    }
                }
            }
        }
        if let destination = segue.destination as? DetailsViewController {
            if let indexPath = sender as? IndexPath {
                let person = frc.object(at: indexPath) as? CDPerson
                destination.cdPerson = person
            } else {
                destination.cdPerson = nil
            }
        }
    }
}

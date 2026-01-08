//
//  UserPreferencesViewController.swift
//  CoreDataApp
//
//  Created by Ruiqing CHEN on 13/04/2025.
//

import UIKit
import CoreData

class UserPreferencesViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    
    // MARK: - Outlets
    @IBOutlet weak var favoriteCollectionView: UICollectionView!
    @IBOutlet weak var blockCollectionView: UICollectionView!
    @IBOutlet weak var favoriteCountLabel: UILabel!
    @IBOutlet weak var blockCountLabel: UILabel!
    
    // MARK: - Properties
    private var favoritePeople: [CDPerson] = []
    private var blockedPeople: [CDPerson] = []
    
    // MARK: - Core Data
    private let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置CollectionView
        favoriteCollectionView.dataSource = self
        favoriteCollectionView.delegate = self
        favoriteCollectionView.layer.borderColor = UIColor(red: 255.0/255.0, green: 168.0/255.0, blue: 172.0/255.0, alpha: 1.0).cgColor
        
        blockCollectionView.dataSource = self
        blockCollectionView.delegate = self
        blockCollectionView.layer.borderColor = UIColor(red: 184.0/255.0, green: 165.0/255.0, blue: 174.0/255.0, alpha: 1.0).cgColor
        
        // 设置布局
        if let flowLayout = favoriteCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            flowLayout.scrollDirection = .horizontal
            flowLayout.minimumLineSpacing = 0
        }
        
        if let flowLayout = blockCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            flowLayout.scrollDirection = .horizontal
            flowLayout.minimumLineSpacing = 0
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadPeopleData()
    }
    
    private func loadPeopleData() {
        // 加载收藏的人员
        let favoriteFetchRequest = NSFetchRequest<CDPerson>(entityName: "CDPerson")
        favoriteFetchRequest.predicate = NSPredicate(format: "isFavorite == %@", NSNumber(value: true))
        favoriteFetchRequest.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
        
        // 加载拉黑的人员
        let blockedFetchRequest = NSFetchRequest<CDPerson>(entityName: "CDPerson")
        blockedFetchRequest.predicate = NSPredicate(format: "isBlocked == %@", NSNumber(value: true))
        blockedFetchRequest.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
        
        do {
            favoritePeople = try context.fetch(favoriteFetchRequest)
            blockedPeople = try context.fetch(blockedFetchRequest)
            
            // 更新统计标签
            updateCountLabels()
            
            // 刷新 CollectionViews
            favoriteCollectionView.reloadData()
            blockCollectionView.reloadData()
        } catch {
            print("加载数据失败: \(error)")
        }
    }
    
    // MARK: - UICollectionViewDelegateFlowLayout
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 240, height: 220)
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == favoriteCollectionView {
            return favoritePeople.count
        } else if collectionView == blockCollectionView {
            return blockedPeople.count
        }
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PersonCell", for: indexPath)
        let person: CDPerson
        if collectionView == favoriteCollectionView {
            person = favoritePeople[indexPath.item]
        } else {
            person = blockedPeople[indexPath.item]
        }
        if let imageView = cell.viewWithTag(1) as? UIImageView {
            if let imageName = person.image {
                let docPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0] as NSString
                let imagePath = docPath.appendingPathComponent(imageName)
                imageView.image = UIImage(contentsOfFile: imagePath)
            } else {
                imageView.image = UIImage(systemName: "person.circle")
            }
            imageView.contentMode = .scaleAspectFill
            imageView.clipsToBounds = true
            imageView.layer.borderColor = UIColor(red: 1.0, green: 232/255.0, blue: 161/255.0, alpha: 1.0).cgColor
        }
        if let nameLabel = cell.viewWithTag(2) as? UILabel {
            nameLabel.text = person.name
        }
        if let cancelButton = cell.viewWithTag(3) as? UIButton {
            cancelButton.tag = indexPath.item + 1000
            
            if collectionView == favoriteCollectionView {
                cancelButton.addTarget(self, action: #selector(removeFavoritePerson(_:)), for: .touchUpInside)
            } else {
                cancelButton.addTarget(self, action: #selector(unblockPerson(_:)), for: .touchUpInside)
            }
        }
        
        return cell
    }
    
    // MARK: - UICollectionViewDelegate
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let selectedPerson: CDPerson
        if collectionView == favoriteCollectionView {
            selectedPerson = favoritePeople[indexPath.item]
        } else {
            selectedPerson = blockedPeople[indexPath.item]
        }
        performSegue(withIdentifier: "segue3", sender: selectedPerson)
    }
    
    // MARK: - Actions
    @objc private func removeFavoritePerson(_ sender: UIButton) {
        let index = sender.tag - 1000
        guard index >= 0 && index < favoritePeople.count else { return }
        
        let person = favoritePeople[index]
        person.isFavorite = false
        
        do {
            try context.save()
            loadPeopleData()
        } catch {
            print("取消收藏失败: \(error)")
        }
    }
    
    @objc private func unblockPerson(_ sender: UIButton) {
        let index = sender.tag - 1000
        guard index >= 0 && index < blockedPeople.count else { return }
        
        let person = blockedPeople[index]
        person.isBlocked = false
        
        do {
            try context.save()
            loadPeopleData()
        } catch {
            print("取消拉黑失败: \(error)")
        }
    }
    
    // MARK: - Helper Methods
    private func updateCountLabels() {
        favoriteCountLabel.text = "\(favoritePeople.count) Favorites"
        blockCountLabel.text = "\(blockedPeople.count) Blocked"
    }
    
    // MARK: - Navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "segue3", let person = sender as? CDPerson {
            if let destinationVC = segue.destination as? PersonOverviewViewController {
                let request = NSFetchRequest<CDPerson>(entityName: "CDPerson")
                request.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
                
                do {
                    let allPeople = try context.fetch(request)
                    if let index = allPeople.firstIndex(of: person) {
                        destinationVC.currentIndex = index
                        destinationVC.people = allPeople
                    }
                } catch {
                    print("获取所有人员数据失败: \(error)")
                }
            }
        }
    }
}

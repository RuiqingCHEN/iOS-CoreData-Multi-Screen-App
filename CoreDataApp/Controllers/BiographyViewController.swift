//
//  BiographyViewController.swift
//  CoreDataApp
//
//  Created by Ruiqing CHEN on 20/04/2025.
//

import UIKit

class BiographyViewController: UIViewController {
    // MARK: - model data
    var cdPerson: CDPerson?
    
    @IBOutlet weak var personNameLabel: UILabel!
    @IBOutlet weak var personImageView: UIImageView!
    @IBOutlet weak var personQuoteLabel: UILabel!
    @IBOutlet weak var bioTextView: UITextView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Update UI with person data
        updatePersonDisplay()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // Refresh the display in case data changed
        updatePersonDisplay()
    }
    
    func updatePersonDisplay() {
        // Only proceed if we have a person object
        guard let person = cdPerson else {
            personNameLabel.text = "No person selected"
            personImageView.image = UIImage(systemName: "person.circle")
            personQuoteLabel.text = ""
            bioTextView.text = ""
            return
        }
        
        // Update name label
        personNameLabel.text = person.name
        
        // Update quote label
        if let quote = person.quote, !quote.isEmpty {
            personQuoteLabel.text = quote
        } else {
            personQuoteLabel.text = "No quote available"
        }
        
        // Update biography text view
        if let bio = person.bio, !bio.isEmpty {
            bioTextView.text = bio
        } else {
            bioTextView.text = "No biography available"
        }
        
        // Update image view
        if let imageName = person.image {
            // Load image from documents directory
            let docPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0] as NSString
            let imagePath = docPath.appendingPathComponent(imageName)
            personImageView.image = UIImage(contentsOfFile: imagePath)
        } else {
            // Set default image if no image is available
            personImageView.image = UIImage(systemName: "person.circle")
        }
    }
}

//
//  DetailsViewController.swift
//  CoreDataApp
//
//  Created by Ruiqing CHEN on 18/03/2025.
//

import UIKit
import CoreData

class DetailsViewController: UIViewController, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
    // MARK: - image methods and vars
    func getImage(name: String) {
        // get the image path
        let docPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0] as NSString
        let imagePath = docPath.appendingPathComponent(name)
        // make the image and place it to personIV
        let image = UIImage(contentsOfFile: imagePath)
        personIV.image = image
    }
    func putImage(name: String) {
        // get the image path
        let docPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0] as NSString
        let imagePath = docPath.appendingPathComponent(name)
        // get a file manager
        let fm = FileManager.default
        // generate the image data
        let image = personIV.image
        let imageData = image?.pngData()
        // fm creates the file
        fm.createFile(atPath: imagePath, contents: imageData)
    }
    let imagePickerController = UIImagePickerController()
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        // dismiss the picker
        dismiss(animated: true)
    }
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        // get the image from info
        let image = info[UIImagePickerController.InfoKey.originalImage] as! UIImage
        // place it IV
        personIV.image = image
        // dismiss
        dismiss(animated: true)
    }
    @IBAction func pickImageAction(_ sender: Any) {
        // setup the picker
        imagePickerController.delegate = self
        imagePickerController.sourceType = .savedPhotosAlbum
        imagePickerController.allowsEditing = false
        // present it
        present(imagePickerController, animated: true)
    }
    //MARK: - core data
    let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    var entity : NSEntityDescription!
    var cdPerson : CDPerson!
    func updatePerson() {
        cdPerson.name  = nameTF.text
        cdPerson.phone = phoneTF.text
        cdPerson.email = emailTF.text
        cdPerson.url   = urlTF.text
        cdPerson.image = imageTF.text
        cdPerson.group = groupTF.text
        do {
            try context.save()
        }
        catch {
            print("CD Context cannot save")
        }
    }
    func insertPerson() {
        entity = NSEntityDescription.entity(forEntityName: "CDPerson", in: context)
        cdPerson = CDPerson(entity: entity, insertInto: context)
        cdPerson.name  = nameTF.text
        cdPerson.phone = phoneTF.text
        cdPerson.email = emailTF.text
        cdPerson.url   = urlTF.text
        cdPerson.image = imageTF.text
        cdPerson.group = groupTF.text
        do {
            try context.save()
        }
        catch {
            print("CD Context cannot save")
        }
    }
    //MARK: - outlets and action
    @IBOutlet weak var nameTF: UITextField!
    @IBOutlet weak var phoneTF: UITextField!
    @IBOutlet weak var emailTF: UITextField!
    @IBOutlet weak var urlTF: UITextField!
    @IBOutlet weak var imageTF: UITextField!
    @IBOutlet weak var groupTF: UITextField!
    @IBOutlet weak var personIV: UIImageView!
    @IBAction func saveAction(_ sender: Any) {
        // test cdPerson to call update or insert
        if cdPerson == nil {
            insertPerson()
        } else {
            updatePerson()
        }
        // put the image to documents
        let image = personIV.image
        if image != nil && imageTF.text != nil {
            putImage(name: imageTF.text!)
        }
        do {
            try context.save()
        } catch {
            print("Failed to save context: \(error)")
        }
        // navigate to the TVC
        navigationController?.popViewController(animated: true)
    }
    @IBAction func undoAction(_ sender: Any) {
        if cdPerson != nil {
            nameTF.text  = cdPerson.name
            phoneTF.text = cdPerson.phone
            emailTF.text = cdPerson.email
            urlTF.text   = cdPerson.url
            imageTF.text = cdPerson.image
            groupTF.text = cdPerson.group
            if let imageName = cdPerson.image, !imageName.isEmpty {
                getImage(name: imageName)
            } else {
                personIV.image = nil
            }
        } else {
            nameTF.text  = ""
            phoneTF.text = ""
            emailTF.text = ""
            urlTF.text   = ""
            imageTF.text = ""
            groupTF.text = ""
            personIV.image = nil
        }
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Details"
        // populate the fields with cdPerson data
        if cdPerson != nil{
            nameTF.text  = cdPerson.name
            phoneTF.text = cdPerson.phone
            emailTF.text = cdPerson.email
            urlTF.text   = cdPerson.url
            imageTF.text = cdPerson.image
            groupTF.text = cdPerson.group
            if imageTF.text != nil {
                getImage(name: imageTF.text!)
            }
        }
    }
}

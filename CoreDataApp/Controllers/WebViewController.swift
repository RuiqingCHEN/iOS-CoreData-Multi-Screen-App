//
//  WebViewController.swift
//  CoreDataApp
//
//  Created by Ruiqing CHEN on 20/04/2025.
//

import UIKit
import WebKit
import Foundation

class WebViewController: UIViewController, WKNavigationDelegate, UITextFieldDelegate {
    // MARK: -Outlets
    @IBOutlet weak var personWebView: WKWebView!
    @IBOutlet weak var urlField: UITextField!
    @IBOutlet weak var progressView: UIProgressView!
    @IBOutlet weak var toolbar: UIToolbar!
    @IBOutlet weak var backButton: UIBarButtonItem!
    @IBOutlet weak var stopButton: UIBarButtonItem!
    @IBOutlet weak var refreshButton: UIBarButtonItem!
    @IBOutlet weak var forwardButton: UIBarButtonItem!
    @IBOutlet weak var searchLabel: UILabel!
    
    // model data
    var urlData: String?
    var kvoContext = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Set up delegates
        personWebView?.navigationDelegate = self
        urlField?.delegate = self
        
        // Configure progress view
        progressView?.progress = 0.0
        progressView?.isHidden = true
        
        // Add observer for progress
        personWebView?.addObserver(self, forKeyPath: #keyPath(WKWebView.estimatedProgress), options: .new, context: &kvoContext)
        
        // Load URL if available
        if let validURL = urlData?.trimmingCharacters(in: .whitespacesAndNewlines), !validURL.isEmpty {
            let title = extractTitle(from: validURL)
            urlField?.text = title?.replacingOccurrences(of: "_", with: " ")
            if let url = URL(string: validURL) {
                let request = URLRequest(url: url)
                personWebView?.load(request)
            }
        } else {
            print("URL is invalid or empty")
        }
        
        // Update buttons initially
        updateToolbarButtons()
    }
    
    // Rest of your methods with nil safety
    
    @IBAction func loadURL(_ sender: Any) {
        performSearch()
    }
    
    @IBAction func goBack(_ sender: Any) {
        if personWebView?.canGoBack == true {
            personWebView?.goBack()
        }
    }
    
    @IBAction func stopLoading(_ sender: Any) {
        personWebView?.stopLoading()
        updateToolbarButtons()
    }
    
    @IBAction func refresh(_ sender: Any) {
        personWebView?.reload()
    }
    
    @IBAction func goForward(_ sender: Any) {
        if personWebView?.canGoForward == true {
            personWebView?.goForward()
        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        performSearch()
        return true
    }
    
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        updateToolbarButtons()
        progressView?.isHidden = false
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        if let currentURL = webView.url {
            if let title = extractTitle(from: currentURL.absoluteString) {
                urlField?.text = title.replacingOccurrences(of: "_", with: " ")
            }
        }
        updateToolbarButtons()
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        updateToolbarButtons()
    }
    
    private func updateToolbarButtons() {
        backButton?.isEnabled = personWebView?.canGoBack == true
        forwardButton?.isEnabled = personWebView?.canGoForward == true
        refreshButton?.isEnabled = true
        stopButton?.isEnabled = personWebView?.isLoading == true
    }
    
    private func extractTitle(from urlString: String) -> String? {
        let prefix = "https://arcane.fandom.com/wiki/"
        if urlString.hasPrefix(prefix) {
            return String(urlString.dropFirst(prefix.count))
        }
        return nil
    }
    
    private func performSearch() {
        guard let searchText = urlField?.text?.trimmingCharacters(in: .whitespacesAndNewlines), !searchText.isEmpty
        else {
            let alert = UIAlertController(title: "Notice", message: "Please enter search content", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        
        let encodedSearchText = searchText.replacingOccurrences(of: " ", with: "_")
        let searchURLString = "https://arcane.fandom.com/wiki/\(encodedSearchText)"
        
        if let url = URL(string: searchURLString) {
            let request = URLRequest(url: url)
            personWebView?.load(request)
        }
        urlField?.resignFirstResponder()
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if context == &kvoContext && keyPath == #keyPath(WKWebView.estimatedProgress) {
            guard let progressView = self.progressView else { return }
            guard let webView = personWebView else { return }
            
            progressView.isHidden = false
            progressView.setProgress(Float(webView.estimatedProgress), animated: true)
            
            if webView.estimatedProgress >= 1.0 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    guard let progressView = self.progressView else { return }
                    progressView.isHidden = true
                    progressView.setProgress(0.0, animated: false)
                }
            }
        } else {
            super.observeValue(forKeyPath: keyPath, of: object, change: change, context: context)
        }
    }
    
    deinit {
        personWebView?.removeObserver(self, forKeyPath: #keyPath(WKWebView.estimatedProgress), context: &kvoContext)
    }
}

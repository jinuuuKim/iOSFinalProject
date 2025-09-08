//
//  NewsWebViewController.swift
//  FinalProject
//
//  Created by 김진우 on 6/14/25.
//

import UIKit
import WebKit

class NewsWebViewController: UIViewController, WKNavigationDelegate {
        
    @IBOutlet weak var webView: WKWebView!
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var listButton: UIButton!
    @IBOutlet weak var bookmarkButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    var newsItem: NewsItem!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        webView.navigationDelegate = self
        
        listButton.setImage(UIImage(systemName: "list.bullet"), for: .normal)
        listButton.setTitle("", for: .normal)
        listButton.tintColor = .systemBlue

        bookmarkButton.setTitle("", for: .normal)
        bookmarkButton.tintColor = .systemBlue
        
        webView.layer.cornerRadius = 12
        webView.layer.masksToBounds = true
        webView.layer.borderWidth = 1
        webView.layer.borderColor = UIColor.lightGray.cgColor
        
        topView.backgroundColor = UIColor(red: 66/255, green: 117/255, blue: 245/255, alpha: 1.0)
        cardView.layer.cornerRadius = 16
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.lightGray.cgColor
        cardView.backgroundColor = UIColor(red: 229/255, green: 234/255, blue: 240/255, alpha: 1.0)
        cardView.layer.masksToBounds = true

        if let url = URL(string: newsItem.link) {
            let request = URLRequest(url: url)
            webView.load(request)
        }
        let isBookmarked = loadBookmarks().contains(where: { $0.link == newsItem.link })
            let iconName = isBookmarked ? "bookmark.fill" : "bookmark"
            bookmarkButton.setImage(UIImage(systemName: iconName), for: .normal)
    }
    
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        activityIndicator.startAnimating()
        activityIndicator.isHidden = false
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        activityIndicator.stopAnimating()
        activityIndicator.isHidden = true
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        activityIndicator.stopAnimating()
        activityIndicator.isHidden = true

        print("❌ 로딩 실패: \(error.localizedDescription)")
    }
        
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        activityIndicator.stopAnimating()
        activityIndicator.isHidden = true
        print("❌ 초기 로딩 실패: \(error.localizedDescription)")
    }

    func loadBookmarks() -> [NewsItem] {
        if let data = UserDefaults.standard.data(forKey: "bookmarkedNews"),
           let saved = try? JSONDecoder().decode([NewsItem].self, from: data) {
            return saved
        }
        return []
    }

    func showAlert(title: String) {
        let alert = UIAlertController(title: title, message: nil, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "확인", style: .default))
        present(alert, animated: true)
    }
    
    @IBAction func listButtonTrapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func bookmarkButtonTrapped(_ sender: UIButton) {
        var bookmarks = loadBookmarks()
        
        if let index = bookmarks.firstIndex(where: { $0.link == newsItem.link }) {
            bookmarks.remove(at: index)
            if let data = try? JSONEncoder().encode(bookmarks) {
                UserDefaults.standard.set(data, forKey: "bookmarkedNews")
            }
            sender.setImage(UIImage(systemName: "bookmark"), for: .normal)
            showAlert(title: "북마크를 취소했습니다.")
            
        } else {
            bookmarks.append(newsItem)
            if let data = try? JSONEncoder().encode(bookmarks) {
                UserDefaults.standard.set(data, forKey: "bookmarkedNews")
            }
            sender.setImage(UIImage(systemName: "bookmark.fill"), for: .normal)
            showAlert(title: "북마크에 추가되었습니다.")
        }
    }
}

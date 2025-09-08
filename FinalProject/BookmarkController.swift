//
//  ViewController.swift
//  FinalProject
//
//  Created by 김진우 on 5/26/25.
//

import UIKit
import SafariServices

class BookmarkController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var cardView: UIView!
    
    var bookmarkedNews: [NewsItem] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        tableView.dataSource = self
        tableView.delegate = self
        
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 100
        tableView.layer.cornerRadius = 12
        tableView.layer.masksToBounds = true
        tableView.layer.borderWidth = 1
        tableView.layer.borderColor = UIColor.lightGray.cgColor
        
        topView.backgroundColor = UIColor(red: 66/255, green: 117/255, blue: 245/255, alpha: 1.0)
        cardView.layer.cornerRadius = 16
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.lightGray.cgColor
        cardView.backgroundColor = UIColor(red: 229/255, green: 234/255, blue: 240/255, alpha: 1.0)
        cardView.layer.masksToBounds = true
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return bookmarkedNews.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let news = bookmarkedNews[indexPath.section]
        let cell = tableView.dequeueReusableCell(withIdentifier: "NewsCell", for: indexPath) as! NewsCell
        cell.configure(with: news)
        return cell
    }

    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 12
    }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return UIView()
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let news = bookmarkedNews[indexPath.section]

        if let vc = storyboard?.instantiateViewController(withIdentifier: "NewsWebViewController") as? NewsWebViewController {
            vc.newsItem = news
            navigationController?.pushViewController(vc, animated: true)
        }
        
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadBookmarks()
        tableView.reloadData()
    }
        
    func loadBookmarks() {
        if let data = UserDefaults.standard.data(forKey: "bookmarkedNews"),
           let saved = try? JSONDecoder().decode([NewsItem].self, from: data) {
            bookmarkedNews = saved
        } else {
            bookmarkedNews = []
        }
    }
}


//
//  ViewController.swift
//  FinalProject
//
//  Created by 김진우 on 5/26/25.
//

import UIKit

class ViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, XMLParserDelegate {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var topView: UIView!
    
    var newsList: [NewsItem] = []
    var currentElement = ""
    var currentTitle = ""
    var currentLink = ""
    var newsTimer: Timer?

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
        
        parseRSS()
        startNewsTimer()
    }

    func parseRSS() {
        let urlStr = "https://news.google.com/rss/search?q=뉴스&hl=ko&gl=KR&ceid=KR:ko"

        guard let url = URL(string: urlStr) else { return }

        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data else {
                print("❌ 데이터 없음")
                return
            }
            
            self.newsList = []

            let parser = XMLParser(data: data)
            parser.delegate = self
            parser.parse()
        }.resume()
    }
    
    func startNewsTimer() {
        newsTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in
            self.parseRSS()
        }
        RunLoop.main.add(newsTimer!, forMode: .common)
    }
    
    func parserDidEndDocument(_ parser: XMLParser) {
        DispatchQueue.main.async {
            self.tableView.reloadData()
            
            let isNotificationEnabled = UserDefaults.standard.bool(forKey: "notificationEnabled")
                    
            let calendar = Calendar.current
            let now = Date()
            let hour = calendar.component(.hour, from: now)
            let minute = calendar.component(.minute, from: now)

            let savedHour = UserDefaults.standard.integer(forKey: "notificationHour")
            let savedMinute = UserDefaults.standard.integer(forKey: "notificationMinute")

            if isNotificationEnabled && hour == savedHour && minute == savedMinute {
                for i in 0..<min(5, self.newsList.count) {
                    let content = UNMutableNotificationContent()
                    content.title = "📰 오늘의 뉴스가 도착했습니다!"
                    content.body = self.newsList[i].title
                    content.sound = .default
                    content.userInfo = ["url": self.newsList[i].link]

                    let request = UNNotificationRequest(identifier: UUID().uuidString,                                                                content: content, trigger: nil)
                    UNUserNotificationCenter.current().add(request)
                }
            }
        }
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String] = [:]) {
        currentElement = elementName
        if elementName == "item" {
            currentTitle = ""
            currentLink = ""
        }
    }
    
    func parser(_ parser: XMLParser, foundCharacters string: String) {
        switch currentElement {
        case "title": currentTitle += string
        case "link": currentLink += string
        default: break
        }
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        if elementName == "item" {
            let cleanedTitle = currentTitle.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            newsList.append(NewsItem(title: cleanedTitle, link: currentLink))
        }
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        return min(newsList.count, 5)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let news = newsList[indexPath.section]
        let cell = tableView.dequeueReusableCell(withIdentifier: "NewsCell", for: indexPath) as! NewsCell
        cell.configure(with: news)
        return cell
    }

    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 12
    }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        let spacer = UIView()
        spacer.backgroundColor = .clear
        return spacer
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let news = newsList[indexPath.section]
        
        if let vc = storyboard?.instantiateViewController(withIdentifier: "NewsWebViewController") as? NewsWebViewController {
            vc.newsItem = news
            navigationController?.pushViewController(vc, animated: true)
        }
        
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

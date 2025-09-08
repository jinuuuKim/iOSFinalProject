//
//  NewsCell.swift
//  FinalProject
//
//  Created by 김진우 on 6/12/25.
//

import UIKit

class NewsCell: UITableViewCell {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var linkLabel: UILabel!

    func configure(with news: NewsItem) {
        titleLabel.text = news.title
        titleLabel.numberOfLines = 0
        linkLabel.text = news.link
        linkLabel.textColor = .gray
        linkLabel.font = UIFont.systemFont(ofSize: 12)
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        contentView.layer.cornerRadius = 12
        contentView.layer.masksToBounds = true
        contentView.layoutMargins = UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)
    }
}

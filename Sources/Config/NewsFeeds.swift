// NewsFeeds.swift
// SituationMonitor — curated RSS feed list (direct fetch, no proxy)
//
// All feeds are publicly available RSS/Atom endpoints.
// Native URLSession has no CORS restriction — fetch directly.

import Foundation

struct NewsFeed {
    let url: String
    let name: String
    let category: FeedCategory
    let region: String
}

enum NewsFeeds {

    // Combine all categories
    static let allFeeds: [NewsFeed] = topNews + conflict + economic + science + climate + cyber

    // MARK: - Top News (Global)

    static let topNews: [NewsFeed] = [
        NewsFeed(url: "https://feeds.reuters.com/reuters/topNews",
                 name: "Reuters", category: .topNews, region: "Global"),
        NewsFeed(url: "https://feeds.bbci.co.uk/news/world/rss.xml",
                 name: "BBC World", category: .topNews, region: "Global"),
        NewsFeed(url: "https://www.aljazeera.com/xml/rss/all.xml",
                 name: "Al Jazeera", category: .topNews, region: "MENA"),
        NewsFeed(url: "https://feeds.dw.com/rss/rss_en_all",
                 name: "DW News", category: .topNews, region: "Europe"),
        NewsFeed(url: "https://www.france24.com/en/rss",
                 name: "France 24", category: .topNews, region: "Europe"),
        NewsFeed(url: "https://feeds.skynews.com/feeds/rss/world.xml",
                 name: "Sky News", category: .topNews, region: "Europe"),
        NewsFeed(url: "https://www.theguardian.com/world/rss",
                 name: "The Guardian", category: .topNews, region: "Europe"),
        NewsFeed(url: "https://rss.nytimes.com/services/xml/rss/nyt/World.xml",
                 name: "NY Times World", category: .topNews, region: "Americas"),
        NewsFeed(url: "https://apnews.com/rss/topnews",
                 name: "AP News", category: .topNews, region: "Global"),
        NewsFeed(url: "https://www.japantimes.co.jp/feed/",
                 name: "Japan Times", category: .topNews, region: "Asia"),
        NewsFeed(url: "https://timesofindia.indiatimes.com/rssfeedstopstories.cms",
                 name: "Times of India", category: .topNews, region: "Asia"),
        NewsFeed(url: "https://www.scmp.com/rss/91/feed",
                 name: "South China Morning Post", category: .topNews, region: "Asia"),
        NewsFeed(url: "https://www.haaretz.com/cmlink/1.628765",
                 name: "Haaretz", category: .topNews, region: "MENA"),
        NewsFeed(url: "https://english.alarabiya.net/tools/rss",
                 name: "Al Arabiya English", category: .topNews, region: "MENA"),
        NewsFeed(url: "https://trtworld.com/rss",
                 name: "TRT World", category: .topNews, region: "Europe"),
        NewsFeed(url: "https://www.rfi.fr/en/rss",
                 name: "RFI English", category: .topNews, region: "Africa"),
        NewsFeed(url: "https://www.voanews.com/api/ztqopeymki",
                 name: "Voice of America", category: .topNews, region: "Global"),
    ]

    // MARK: - Conflict / Security

    static let conflict: [NewsFeed] = [
        NewsFeed(url: "https://www.bellingcat.com/feed/",
                 name: "Bellingcat", category: .conflict, region: "Global"),
        NewsFeed(url: "https://www.rferl.org/api/zyrqopeymki",
                 name: "RFE/RL", category: .conflict, region: "E. Europe"),
        NewsFeed(url: "https://kyivindependent.com/feed/",
                 name: "Kyiv Independent", category: .conflict, region: "Europe"),
        NewsFeed(url: "https://www.defensenews.com/rss/",
                 name: "Defense News", category: .military, region: "Global"),
        NewsFeed(url: "https://breakingdefense.com/feed/",
                 name: "Breaking Defense", category: .military, region: "Global"),
        NewsFeed(url: "https://www.janes.com/feeds/news",
                 name: "Jane's", category: .military, region: "Global"),
    ]

    // MARK: - Economic / Markets

    static let economic: [NewsFeed] = [
        NewsFeed(url: "https://feeds.bloomberg.com/markets/news.rss",
                 name: "Bloomberg Markets", category: .economic, region: "Global"),
        NewsFeed(url: "https://feeds.a.dj.com/rss/RSSWorldNews.xml",
                 name: "Wall Street Journal", category: .economic, region: "Global"),
        NewsFeed(url: "https://www.ft.com/?format=rss",
                 name: "Financial Times", category: .economic, region: "Global"),
        NewsFeed(url: "https://www.imf.org/en/News/rss?language=eng&category=PR",
                 name: "IMF", category: .economic, region: "Global"),
    ]

    // MARK: - Science / Technology

    static let science: [NewsFeed] = [
        NewsFeed(url: "https://www.science.org/rss/news_current.xml",
                 name: "Science Magazine", category: .science, region: "Global"),
        NewsFeed(url: "https://feeds.nature.com/nature/rss/current",
                 name: "Nature", category: .science, region: "Global"),
        NewsFeed(url: "https://spacenews.com/feed/",
                 name: "Space News", category: .science, region: "Global"),
        NewsFeed(url: "https://www.nasa.gov/rss/dyn/breaking_news.rss",
                 name: "NASA", category: .science, region: "Global"),
    ]

    // MARK: - Climate / Environment

    static let climate: [NewsFeed] = [
        NewsFeed(url: "https://insideclimatenews.org/feed/",
                 name: "Inside Climate News", category: .climate, region: "Global"),
        NewsFeed(url: "https://www.carbonbrief.org/feed",
                 name: "Carbon Brief", category: .climate, region: "Global"),
        NewsFeed(url: "https://www.climatechangenews.com/feed/",
                 name: "Climate Change News", category: .climate, region: "Global"),
    ]

    // MARK: - Cyber / Tech Security

    static let cyber: [NewsFeed] = [
        NewsFeed(url: "https://feeds.feedburner.com/TheHackersNews",
                 name: "The Hacker News", category: .cyber, region: "Global"),
        NewsFeed(url: "https://krebsonsecurity.com/feed/",
                 name: "Krebs on Security", category: .cyber, region: "Global"),
        NewsFeed(url: "https://www.darkreading.com/rss.xml",
                 name: "Dark Reading", category: .cyber, region: "Global"),
    ]
}

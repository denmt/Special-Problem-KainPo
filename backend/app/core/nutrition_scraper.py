"""
Nutrition Education Content Scraper
Scrapes articles from FNRI-DOST and NNC Philippines websites.
"""

import httpx
from bs4 import BeautifulSoup
from typing import Optional
import re
import logging

logger = logging.getLogger(__name__)

HEADERS = {
    "User-Agent": "KainPo/1.0 (Nutrition Education Research; CMSC 190 Thesis)"
}


def estimate_read_time(text: str) -> str:
    word_count = len(text.split())
    minutes = max(1, round(word_count / 200))
    return f"{minutes} min read"


def categorize_article(title: str, content: str) -> str:
    text = (title + " " + content).lower()
    if any(w in text for w in ["diabetes", "glycemic", "blood sugar", "insulin"]):
        return "Diabetes"
    if any(w in text for w in ["hypertension", "blood pressure", "sodium", "salt", "low-sodium"]):
        return "Hypertension"
    if any(w in text for w in ["weight", "obesity", "overweight", "diet", "slimming", "portion"]):
        return "Weight Management"
    if any(w in text for w in ["breastfeed", "infant", "child", "stunting", "malnutrition"]):
        return "Maternal & Child"
    if any(w in text for w in ["vitamin", "mineral", "iron", "calcium", "iodine", "micronutrient"]):
        return "Vitamins & Minerals"
    return "General Nutrition"


async def scrape_fnri_articles() -> list[dict]:
    """Scrape nutrition articles from FNRI Writers Pool."""
    articles = []

    async with httpx.AsyncClient(headers=HEADERS, timeout=30, follow_redirects=True) as client:
        # Scrape the food-and-nutrition category listing
        try:
            resp = await client.get(
                "https://www.fnri.dost.gov.ph/index.php/publications/writers-pool-corner/57-food-and-nutrition"
            )
            resp.raise_for_status()
            soup = BeautifulSoup(resp.text, "html.parser")

            # Find article links - FNRI uses Joomla CMS
            for link in soup.select("a[href*='/publications/writers-pool-corner/57-food-and-nutrition/']"):
                href = link.get("href", "")
                title = link.get_text(strip=True)

                if not title or len(title) < 10 or href.endswith("/57-food-and-nutrition"):
                    continue

                url = href if href.startswith("http") else f"https://www.fnri.dost.gov.ph{href}"

                # Fetch individual article
                try:
                    article_resp = await client.get(url)
                    article_resp.raise_for_status()
                    article_soup = BeautifulSoup(article_resp.text, "html.parser")

                    # Extract content from article body
                    content_div = article_soup.select_one(".item-page") or article_soup.select_one("article") or article_soup.select_one("#content")
                    content = content_div.get_text(separator="\n", strip=True) if content_div else ""

                    # Get first paragraph as description
                    paragraphs = content_div.find_all("p") if content_div else []
                    description = ""
                    for p in paragraphs:
                        text = p.get_text(strip=True)
                        if len(text) > 30:
                            description = text[:200]
                            break

                    if content and len(content) > 50:
                        articles.append({
                            "title": title,
                            "description": description or title,
                            "content": content[:5000],
                            "category": categorize_article(title, content),
                            "content_type": "article",
                            "source": "FNRI-DOST",
                            "source_url": url,
                            "read_time": estimate_read_time(content),
                        })
                except Exception as e:
                    logger.warning(f"Failed to fetch FNRI article {url}: {e}")
                    continue

        except Exception as e:
            logger.error(f"Failed to scrape FNRI listing: {e}")

    return articles


async def scrape_nnc_articles() -> list[dict]:
    """Scrape nutrition articles from NNC Featured Articles."""
    articles = []

    async with httpx.AsyncClient(headers=HEADERS, timeout=30, follow_redirects=True) as client:
        try:
            resp = await client.get("https://www.nnc.gov.ph/39-featured-articles")
            resp.raise_for_status()
            soup = BeautifulSoup(resp.text, "html.parser")

            for link in soup.select("a[href*='featured-articles/']"):
                href = link.get("href", "")
                title = link.get_text(strip=True)

                if not title or len(title) < 10 or href.endswith("/39-featured-articles"):
                    continue

                url = href if href.startswith("http") else f"https://www.nnc.gov.ph{href}"

                try:
                    article_resp = await client.get(url)
                    article_resp.raise_for_status()
                    article_soup = BeautifulSoup(article_resp.text, "html.parser")

                    content_div = article_soup.select_one(".item-page") or article_soup.select_one("article") or article_soup.select_one("#content")
                    content = content_div.get_text(separator="\n", strip=True) if content_div else ""

                    paragraphs = content_div.find_all("p") if content_div else []
                    description = ""
                    for p in paragraphs:
                        text = p.get_text(strip=True)
                        if len(text) > 30:
                            description = text[:200]
                            break

                    if content and len(content) > 50:
                        articles.append({
                            "title": title,
                            "description": description or title,
                            "content": content[:5000],
                            "category": categorize_article(title, content),
                            "content_type": "article",
                            "source": "NNC Philippines",
                            "source_url": url,
                            "read_time": estimate_read_time(content),
                        })
                except Exception as e:
                    logger.warning(f"Failed to fetch NNC article {url}: {e}")
                    continue

        except Exception as e:
            logger.error(f"Failed to scrape NNC listing: {e}")

    return articles


async def scrape_all() -> list[dict]:
    """Scrape from all sources and return combined list."""
    fnri = await scrape_fnri_articles()
    nnc = await scrape_nnc_articles()

    # Deduplicate by title
    seen = set()
    combined = []
    for article in fnri + nnc:
        key = article["title"].lower().strip()
        if key not in seen:
            seen.add(key)
            combined.append(article)

    logger.info(f"Scraped {len(combined)} articles total ({len(fnri)} FNRI, {len(nnc)} NNC)")
    return combined

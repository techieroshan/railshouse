require "test_helper"
require "set"
require "uri"

class InternalLinksTest < ActionDispatch::IntegrationTest
  SEED_PATHS = [
    "/",
    "/company/index",
    "/company/team",
    "/services/index",
    "/services/consulting",
    "/services/migration",
    "/services/maintenance",
    "/services/staffing",
    "/services/development",
    "/services/testing",
    "/services/seo",
    "/services/refactoring",
    "/services/frontend",
    "/services/performance",
    "/services/training",
    "/services/advisory",
    "/portfolio",
    "/articles",
    "/contact/index",
    "/contact/quote",
    "/sitemap.xml"
  ].freeze

  test "all internal links return success without 404 or 500 errors" do
    queue = SEED_PATHS.map { |path| [path, "seed"] }
    Article.find_each { |a| queue << [article_path(a), "seed"] }
    Portfolio.find_each { |p| queue << [portfolio_path(p), "seed"] }

    visited = Set.new
    broken = []

    until queue.empty?
      path, source = queue.shift
      normalized = normalize_path(path)
      next if normalized.nil? || visited.include?(normalized)

      visited.add(normalized)

      begin
        get normalized
      rescue ActionController::RoutingError, StandardError => e
        broken << "#{normalized} (linked from #{source}): raised #{e.class}: #{e.message}"
        next
      end

      if response.redirect?
        location = response.headers["Location"]
        redirect_target = normalize_path(location)
        queue << [redirect_target, normalized] if redirect_target && !visited.include?(redirect_target)
        next
      end

      unless response.successful?
        broken << "#{normalized} (linked from #{source}): HTTP #{response.status}"
        next
      end

      next unless response.media_type == "text/html"

      doc = Nokogiri::HTML(response.body)
      doc.css("a[href]").each do |link|
        next if link["data-turbo-method"].present? && link["data-turbo-method"].downcase != "get"
        next if link["data-method"].present? && link["data-method"].downcase != "get"

        href = link["href"].to_s.strip
        next_path = normalize_path(href)
        next if next_path.nil? || visited.include?(next_path)

        queue << [next_path, normalized]
      end
    end

    assert_empty broken, "Broken internal links found:\n#{broken.join("\n")}"
    assert_operator visited.size, :>=, SEED_PATHS.size, "Expected to crawl at least all seed paths"
  end

  private

  def normalize_path(href)
    return nil if href.blank?
    return nil if href.start_with?("#", "mailto:", "tel:", "javascript:", "data:")

    uri = URI.parse(href)
    return nil if uri.host.present? && !%w[www.example.com example.com localhost 127.0.0.1].include?(uri.host)

    path = uri.path.presence || "/"
    return nil unless path.start_with?("/")

    uri.query.present? ? "#{path}?#{uri.query}" : path
  rescue URI::InvalidURIError
    nil
  end
end

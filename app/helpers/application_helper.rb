module ApplicationHelper
  # Obfuscate email addresses to prevent bots from scraping them
  def obfuscated_email(email, options = {})
    # Split email into parts
    local, domain = email.split('@')
    
    # Create obfuscated version using HTML entities and CSS
    obfuscated = local.chars.map { |c| "&##{c.ord};" }.join + 
                 "&#64;" + 
                 domain.chars.map { |c| "&##{c.ord};" }.join
    
    # Create link with additional obfuscation
    link_text = options[:text] || obfuscated
    css_class = options[:class] || ''
    
    content_tag(:a, 
      link_text.html_safe, 
      href: "mailto:#{obfuscated}".html_safe,
      class: css_class,
      data: { email: obfuscated }
    )
  end
  
  # Generate current year for copyright
  def current_year
    Time.current.year
  end

  # Deterministically map each article to a unique contextual image
  def article_image_for(article)
    title = article&.title.to_s.downcase
    return "blog2.png" if title.include?("scaling")
    return "blog5.png" if title.include?("authentication") || title.include?("secure")
    return "blog4.png" if title.include?("legacy")
    return "blog6.png" if title.include?("api") || title.include?("mobile")
    return "blog1.png" if title.include?("upgrade guide") || title.include?("playbook")
    return "blog3.png" if title.include?("checklist") || title.include?("testing")

    idx = ((article&.id.to_i - 1) % 6) + 1
    "blog#{idx}.png"
  end
end

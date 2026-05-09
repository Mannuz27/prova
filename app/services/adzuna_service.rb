class AdzunaService
  include HTTParty
  base_uri 'https://api.adzuna.com/v1/api'

  CACHE_EXPIRY     = 10.minutes
  RESULTS_PER_PAGE = 12
  MAX_RETRIES      = 3
  RETRY_WAIT       = 1

  def initialize
    @app_id  = Rails.application.credentials.adzuna[:app_id]
    @app_key = Rails.application.credentials.adzuna[:app_key]
  end

  def search(role:, city:, page: 1, salary_min: nil, salary_max: nil, contract_type: nil)
    role = sanitize_input(role)
    city = sanitize_input(city)
    cache_key = "adzuna/#{role.downcase}/#{city.downcase}/#{page}/#{salary_min}/#{salary_max}/#{contract_type}"

    Rails.cache.fetch(cache_key, expires_in: CACHE_EXPIRY) do
      fetch_with_retry(role: role, city: city, page: page, salary_min: salary_min, salary_max: salary_max, contract_type: contract_type)
    end
  end

  private

  def fetch_with_retry(role:, city:, page:, salary_min: nil, salary_max: nil, contract_type: nil, attempt: 1)
    query = {
      app_id:           @app_id,
      app_key:          @app_key,
      what:             role,
      where:            city,
      results_per_page: RESULTS_PER_PAGE
    }

    query[:salary_min] = salary_min  if salary_min.present?
    query[:salary_max] = salary_max  if salary_max.present?
    query[:full_time]  = 1           if contract_type == 'full_time'
    query[:part_time]  = 1           if contract_type == 'part_time'
    query[:contract]   = 1           if contract_type == 'contract'
    query[:permanent]  = 1           if contract_type == 'permanent'

    response = self.class.get("/jobs/it/search/#{page}", query: query)

    if response.success?
      parse_results(response.parsed_response)
    elsif [502, 503, 504].include?(response.code) && attempt < MAX_RETRIES
      sleep RETRY_WAIT
      fetch_with_retry(role: role, city: city, page: page, salary_min: salary_min, salary_max: salary_max, contract_type: contract_type, attempt: attempt + 1)
    elsif [502, 503, 404].include?(response.code)
      { error: nil, results: [], total: 0, total_pages: 0 }
    else
      { error: "Errore API: #{response.code}", results: [], total: 0, total_pages: 0 }
    end
  end

  def sanitize_input(input)
    input.to_s.gsub(/[<>\"'%;()&+]/, '').strip.truncate(100)
  end

  def parse_results(data)
    results = data['results'] || []
    count   = data['count'].to_i

    jobs = results.map do |job|
      {
        title:       job['title'],
        company:     job.dig('company', 'display_name') || 'Azienda non specificata',
        location:    job.dig('location', 'display_name') || 'Località non specificata',
        description: job['description'],
        salary_min:  job['salary_min'],
        salary_max:  job['salary_max'],
        url:         job['redirect_url'],
        created:     job['created']
      }
    end

    {
      total:       count,
      results:     jobs,
      total_pages: (count.to_f / RESULTS_PER_PAGE).ceil
    }
  end
end
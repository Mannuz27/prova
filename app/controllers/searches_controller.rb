class SearchesController < ApplicationController
  before_action :authenticate_user!

  def index
    if params[:role].present? && params[:city].present?
      @page          = (params[:page] || 1).to_i
      @page          = 1 if @page < 1
      @salary_min    = params[:salary_min].presence
      @salary_max    = params[:salary_max].presence
      @contract_type = params[:contract_type].presence

      service  = AdzunaService.new
      response = service.search(
        role:          params[:role],
        city:          params[:city],
        page:          @page,
        salary_min:    @salary_min,
        salary_max:    @salary_max,
        contract_type: @contract_type
      )

      @jobs        = response[:results]
      @total       = response[:total]
      @total_pages = response[:total_pages]
      @error       = response[:error]

      # Salva nello storico solo alla prima pagina
      if @page == 1 && @jobs&.any?
        current_user.search_histories.create(
          role:          params[:role],
          city:          params[:city],
          salary_min:    @salary_min,
          salary_max:    @salary_max,
          contract_type: @contract_type,
          results_count: @total
        )
        # Mantieni solo gli ultimi 50 elementi nello storico
        oldest = current_user.search_histories.order(created_at: :asc).first
        oldest.destroy if current_user.search_histories.count > 50
      end

      if @total_pages > 0 && @page > @total_pages
        redirect_to search_path(role: params[:role], city: params[:city], page: @total_pages) and return
      end
    end

    @role = params[:role]
    @city = params[:city]
  end
end
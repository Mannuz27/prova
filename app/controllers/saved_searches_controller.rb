class SavedSearchesController < ApplicationController
  before_action :authenticate_user!

  def create
    @saved_search = current_user.saved_searches.new(
      role: params[:role],
      city: params[:city]
    )

    if @saved_search.save
      redirect_back fallback_location: search_path(role: params[:role], city: params[:city]),
                    notice: "Ricerca salvata con successo!"
    else
      redirect_back fallback_location: search_path(role: params[:role], city: params[:city]),
                    alert: @saved_search.errors.full_messages.join(', ')
    end
  end

  def destroy
    @saved_search = current_user.saved_searches.find(params[:id])
    @saved_search.destroy
    redirect_back fallback_location: dashboard_path, notice: "Ricerca rimossa."
  end
end
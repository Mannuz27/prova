class DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    @saved_searches  = current_user.saved_searches.order(created_at: :desc)
    @search_histories = current_user.search_histories.order(created_at: :desc).limit(20)
  end
end
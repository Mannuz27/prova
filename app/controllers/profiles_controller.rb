class ProfilesController < ApplicationController
  before_action :authenticate_user!

  def show
  end

  def edit
  end

  def update
    if params[:user][:password].blank?
      params[:user].delete(:password)
      params[:user].delete(:password_confirmation)
    end

    if current_user.update_with_password(profile_params)
      bypass_sign_in(current_user)
      redirect_to profile_path, notice: "Profilo aggiornato con successo!"
    else
      render :edit
    end
  end

  private

  def profile_params
    params.require(:user).permit(
      :name, :email, :password, :password_confirmation, :current_password
    )
  end
end
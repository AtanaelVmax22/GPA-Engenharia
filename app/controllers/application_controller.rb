class ApplicationController < ActionController::Base
  allow_browser versions: :modern

  include Pagy::Backend

  before_action :authenticate_user!
  before_action :exigir_troca_de_senha!

  def after_sign_in_path_for(resource)
    if resource.respond_to?(:forcar_troca_senha?) &&
       resource.forcar_troca_senha?
      edit_senha_inicial_path
    else
      dashboard_path
    end
  end

  def after_sign_out_path_for(resource_or_scope)
    new_user_session_path
  end

  protected

  def require_admin!
    return if current_user&.admin?

    redirect_to dashboard_path,
      alert: "Acesso negado. Apenas administradores podem realizar esta ação."
  end

  private

  def exigir_troca_de_senha!
    return unless user_signed_in?
    return unless current_user.forcar_troca_senha?

    # Permite o funcionamento do login, logout e recuperação de senha.
    return if devise_controller?

    # Permite acessar o formulário obrigatório de troca de senha.
    return if controller_path == "senhas_iniciais"

    redirect_to edit_senha_inicial_path,
      alert: "Por segurança, você precisa definir sua senha pessoal antes de continuar."
  end
end
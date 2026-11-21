class SenhasIniciaisController < ApplicationController
  before_action :authenticate_user!

  def edit
    @usuario = current_user

    unless @usuario.forcar_troca_senha?
      redirect_to dashboard_path
    end
  end

  def update
    @usuario = current_user

    unless @usuario.forcar_troca_senha?
      redirect_to dashboard_path
      return
    end

    dados = senha_params

    senha_atual = dados[:senha_atual].to_s
    nova_senha = dados[:password].to_s
    confirmacao = dados[:password_confirmation].to_s

    unless @usuario.valid_password?(senha_atual)
      @usuario.errors.add(:base, "A senha temporária está incorreta.")
      render :edit, status: :unprocessable_entity
      return
    end

    if nova_senha.length < 12
      @usuario.errors.add(:base, "A nova senha deve ter pelo menos 12 caracteres.")
      render :edit, status: :unprocessable_entity
      return
    end

    if nova_senha == senha_atual
      @usuario.errors.add(:base, "A nova senha precisa ser diferente da senha temporária.")
      render :edit, status: :unprocessable_entity
      return
    end

    if nova_senha != confirmacao
      @usuario.errors.add(:base, "A confirmação da senha está incorreta.")
      render :edit, status: :unprocessable_entity
      return
    end

    @usuario.assign_attributes(
      password: nova_senha,
      password_confirmation: confirmacao,
      forcar_troca_senha: false
    )

    if @usuario.save
      sign_out(:user)

      redirect_to new_user_session_path,
        notice: "Senha alterada com sucesso! Entre novamente com sua nova senha."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def senha_params
    params.require(:troca_senha).permit(
      :senha_atual,
      :password,
      :password_confirmation
    )
  end
end
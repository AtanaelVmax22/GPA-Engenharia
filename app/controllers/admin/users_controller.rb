class Admin::UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!

  before_action :set_user,
    only: [
      :show,
      :edit,
      :update,
      :destroy
    ]

  # ==========================================
  # LISTAGEM
  # ==========================================

  def index
    @users = User.order(:nome, :email)
  end

  # ==========================================
  # DETALHES
  # ==========================================

  def show
  end

  # ==========================================
  # NOVO USUÁRIO
  # ==========================================

  def new
    @user = User.new(
      role: :tecnico,
      ativo: true
    )
  end

  # ==========================================
  # CADASTRAR USUÁRIO
  # ==========================================

  def create
  @user = User.new(user_create_params)

  @user.ativo = true

  # Todo novo funcionário deverá definir sua senha pessoal.
  @user.forcar_troca_senha = true

  if @user.save
    redirect_to admin_users_path,
      notice: "Usuário cadastrado. No primeiro acesso, deverá definir sua senha pessoal."
  else
    render :new,
      status: :unprocessable_entity
  end
end

  # ==========================================
  # EDITAR
  # ==========================================

  def edit
  end

  # ==========================================
  # ATUALIZAR
  # ==========================================

  def update
    atributos = user_update_params.to_h

    def user_update_params
  params.require(:user).permit(
    :nome,
    :email,
    :telefone,
    :role,
    :ativo,
    :forcar_troca_senha,
    :password,
    :password_confirmation
  )
end

    if atributos["password"].blank?
      atributos.delete("password")
      atributos.delete("password_confirmation")
    end

    # Se o administrador definir uma nova senha,
    # o funcionário precisará substituí-la no próximo login.
    if atributos["password"].present?
    atributos["forcar_troca_senha"] = true
    end

    novo_role = atributos.fetch("role", @user.role)
    novo_ativo = ActiveModel::Type::Boolean.new.cast(
      atributos.fetch("ativo", @user.ativo)
    )

    # Impede o administrador de retirar
    # suas próprias permissões.
    if @user == current_user && novo_role != "admin"
      redirect_to admin_users_path,
        alert: "Você não pode remover sua própria permissão administrativa."
      return
    end

    # Impede a suspensão da própria conta.
    if @user == current_user && !novo_ativo
      redirect_to admin_users_path,
        alert: "Você não pode suspender sua própria conta."
      return
    end

    # Protege o último administrador ativo.
    if @user.admin? &&
       @user.ativo? &&
       (novo_role != "admin" || !novo_ativo) &&
       User.admin.where(ativo: true).count <= 1

      redirect_to admin_users_path,
        alert: "O último administrador ativo não pode ser desativado ou rebaixado."
      return
    end

    if novo_ativo
      atributos["desativado_em"] = nil
      atributos["desativado_por_id"] = nil
    elsif @user.ativo?
      atributos["desativado_em"] = Time.current
      atributos["desativado_por_id"] = current_user.id
    end

    if @user.update(atributos)
      redirect_to admin_users_path,
        notice: "Usuário atualizado com sucesso."
    else
      render :edit,
        status: :unprocessable_entity
    end
  end

  # ==========================================
  # EXCLUIR
  # ==========================================

  def destroy
    if @user == current_user
      redirect_to admin_users_path,
        alert: "Você não pode excluir sua própria conta."
      return
    end

    if @user.admin? &&
   @user.ativo? &&
   User.admin.where(ativo: true).count <= 1

  redirect_to admin_users_path,
    alert: "O último administrador ativo não pode ser excluído."

  return
end

    @user.destroy

    redirect_to admin_users_path,
      notice: "Usuário removido com sucesso."
  end

  private

  # ==========================================
  # LOCALIZAR USUÁRIO
  # ==========================================

  def set_user
    @user = User.find(params[:id])
  end

  # ==========================================
  # AUTORIZAÇÃO
  # ==========================================

  def require_admin!
    return if current_user&.admin?

    redirect_to dashboard_path,
      alert: "Acesso permitido somente para administradores."
  end

  # ==========================================
  # PARÂMETROS DE CADASTRO
  # ==========================================

  def user_create_params
    params.require(:user).permit(
      :nome,
      :email,
      :telefone,
      :role,
      :password,
      :password_confirmation
    )
  end

  # ==========================================
  # PARÂMETROS DE ATUALIZAÇÃO
  # ==========================================

  def user_update_params
    params.require(:user).permit(
      :nome,
      :email,
      :telefone,
      :role,
      :ativo,
      :password,
      :password_confirmation
    )
  end
end
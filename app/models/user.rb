class User < ApplicationRecord
  # ==========================================
  # AUTENTICAÇÃO
  # ==========================================

  # :registerable foi removido para impedir
  # o cadastro público de usuários.
  devise :database_authenticatable,
         :recoverable,
         :validatable,
         :lockable,
         :timeoutable

  # ==========================================
  # PERMISSÕES
  # ==========================================

  enum :role, {
    tecnico: 0,
    admin: 1
  }, default: :tecnico

  # ==========================================
  # RELACIONAMENTOS
  # ==========================================

  has_many :historico_tecnicos, dependent: :destroy
  has_many :post_tecnicos, dependent: :destroy
  has_many :comentarios, dependent: :destroy
  has_many :checklists, dependent: :destroy
  has_many :condominio_tecnicos, dependent: :destroy

  has_many :condominios_autorizados,
    through: :condominio_tecnicos,
    source: :condominio

  # ==========================================
  # VALIDAÇÕES
  # ==========================================

  validates :nome, presence: true
  validates :role, presence: true

  before_validation :set_default_role, on: :create

  # ==========================================
  # CONTROLE DE ACESSO
  # ==========================================

  def active_for_authentication?
    super && ativo?
  end

  def inactive_message
    ativo? ? super : :inactive
  end

  # ==========================================
  # MÉTODOS AUXILIARES
  # ==========================================

  def nome_para_select
    nome.presence || email
  end

  private

  def set_default_role
    self.role ||= :tecnico
  end
end
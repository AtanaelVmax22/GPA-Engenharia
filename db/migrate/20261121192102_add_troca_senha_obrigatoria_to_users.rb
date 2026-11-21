class AddTrocaSenhaObrigatoriaToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users,
      :forcar_troca_senha,
      :boolean,
      default: false,
      null: false
  end
end
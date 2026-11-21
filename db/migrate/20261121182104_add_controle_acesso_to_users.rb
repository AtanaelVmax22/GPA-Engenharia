class AddControleAcessoToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users,
      :ativo,
      :boolean,
      default: true,
      null: false

    add_column :users,
      :desativado_em,
      :datetime

    add_reference :users,
      :desativado_por,
      foreign_key: {
        to_table: :users
      },
      index: true
  end
end
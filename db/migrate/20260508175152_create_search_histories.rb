class CreateSearchHistories < ActiveRecord::Migration[6.1]
  def change
    create_table :search_histories do |t|
      t.references :user, null: false, foreign_key: true
      t.string :role
      t.string :city
      t.integer :salary_min
      t.integer :salary_max
      t.string :contract_type
      t.integer :results_count

      t.timestamps
    end
  end
end

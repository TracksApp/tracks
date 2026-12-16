class ReplaceRememberTokensWithDigests < ActiveRecord::Migration[7.2]
  def up
    execute "UPDATE users SET remember_token = NULL, remember_token_expires_at = NULL"
    rename_column :users, :remember_token, :remember_token_digest
    add_index :users, :remember_token_digest, unique: true
  end

  def down
    execute "UPDATE users SET remember_token_digest = NULL, remember_token_expires_at = NULL"
    remove_index :users, :remember_token_digest
    rename_column :users, :remember_token_digest, :remember_token
  end
end

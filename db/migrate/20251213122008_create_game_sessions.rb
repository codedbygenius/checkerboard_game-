class CreateGameSessions < ActiveRecord::Migration[8.0]
  def change
    create_table :game_sessions do |t|
      t.text :game_state
      t.string :current_player
      t.string :status
      t.string :winner

      t.timestamps
    end
  end
end

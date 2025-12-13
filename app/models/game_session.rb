class GameSession < ApplicationRecord
  validates :current_player, presence: true, inclusion: { in: %w[red black] }
  validates :status, presence: true, inclusion: { in: %w[active completed draw] }

  def serialize_game(game)
    self.game_state = game.to_hash.to_json
    self.current_player = game.current_player.to_s
    self.status = game.status.to_s
    self.winner = game.winner&.to_s
  end

  def deserialize_game
    return Checkerboard::CheckerboardGame.new unless game_state.present?

    state = JSON.parse(game_state, symbolize_names: true)
    Checkerboard::CheckerboardGame.new(state)
  end

  def active?
    status == 'active'
  end

  def completed?
    status == 'completed'
  end
end

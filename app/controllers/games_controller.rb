class GamesController < ApplicationController
  before_action :load_game_session, only: [:show, :move, :restart, :valid_moves]

  # ... existing actions ...

  def valid_moves
    game = @game_session.deserialize_game
    from_row = params[:from_row].to_i
    from_col = params[:from_col].to_i

    square = game.board.square_at(from_row, from_col)

    if square&.piece && square.piece.color == game.current_player
      valid_squares = square.piece.valid_moves(game.board).map do |sq|
        { row: sq.row, col: sq.col }
      end

      render json: { success: true, valid_moves: valid_squares }
    else
      render json: { success: false, valid_moves: [] }
    end
  end

  private

  def load_game_session
    @game_session = GameSession.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: 'Game not found'
  end
end

module Checkerboard
  class CheckerboardGame
    attr_reader :board, :current_player, :status, :winner

    PLAYERS = [:red, :black].freeze

    def initialize(state = nil)
      if state
        load_state(state)
      else
        @board = Board.new
        @current_player = :red # Red always starts
        @status = :active
        @winner = nil
        @move_history = []
      end
    end

    # Execute a move from one square to another
    def make_move(from_row, from_col, to_row, to_col)
      return { success: false, error: 'Game is not active' } unless active?

      from_square = @board.square_at(from_row, from_col)
      to_square = @board.square_at(to_row, to_col)

      return { success: false, error: 'Invalid square coordinates' } unless from_square && to_square
      return { success: false, error: 'No piece at origin' } unless from_square.piece
      return { success: false, error: 'Not your piece' } unless from_square.piece.color == @current_player
      return { success: false, error: 'Destination occupied' } if to_square.piece

      move = Move.new(from_square, to_square, @board)

      unless move.valid_for_piece?(from_square.piece, @board)
        return { success: false, error: 'Invalid move for this piece' }
      end

      # Check if captures are available and enforce mandatory capture
      available_captures = find_all_captures_for_player(@current_player)
      if available_captures.any? && !move.is_capture?
        return { success: false, error: 'Must capture when possible' }
      end

      # Execute the move
      execute_move(move)

      # Check for additional captures (multi-jump)
      if move.is_capture? && can_capture_again?(to_square)
        # Player can jump again with the same piece - don't switch turns
        return { success: true, must_continue: true }
      end

      # Switch turns
      switch_player

      # Check win condition
      check_game_over

      { success: true, must_continue: false }
    end

    # Serialize game state for persistence
    def to_hash
      {
        board: @board.to_hash,
        current_player: @current_player,
        status: @status,
        winner: @winner,
        move_history: @move_history
      }
    end

    def active?
      @status == :active
    end

    def game_over?
      @status == :completed || @status == :draw
    end

    private

    def load_state(state)
      @board = Board.from_hash(state[:board])
      @current_player = state[:current_player].to_sym
      @status = state[:status].to_sym
      @winner = state[:winner]&.to_sym
      @move_history = state[:move_history] || []
    end

    def execute_move(move)
      from_square = move.from_square
      to_square = move.to_square
      piece = from_square.piece

      # Handle capture
      if move.is_capture?
        captured_square = move.captured_square
        captured_square.piece = nil if captured_square
      end

      # Move piece
      to_square.piece = piece
      from_square.piece = nil

      # Update piece position
      piece.row = to_square.row
      piece.col = to_square.col

      # Check for kinging
      if should_be_kinged?(piece)
        piece.make_king!
      end

      # Record move
      @move_history << {
        from: [from_square.row, from_square.col],
        to: [to_square.row, to_square.col],
        captured: move.is_capture?,
        player: @current_player
      }
    end

    def should_be_kinged?(piece)
      return false if piece.king?

      if piece.color == :red && piece.row == 7
        true
      elsif piece.color == :black && piece.row == 0
        true
      else
        false
      end
    end

    def find_all_captures_for_player(player)
      captures = []
      @board.pieces_for_color(player).each do |piece|
        square = @board.square_at(piece.row, piece.col)
        piece.valid_moves(@board).each do |to_square|
          move = Move.new(square, to_square, @board)
          captures << move if move.is_capture?
        end
      end
      captures
    end

    def can_capture_again?(square)
      return false unless square.piece

      piece = square.piece
      piece.valid_moves(@board).any? do |to_square|
        move = Move.new(square, to_square, @board)
        move.is_capture?
      end
    end

    def switch_player
      @current_player = @current_player == :red ? :black : :red
    end

    def check_game_over
      current_pieces = @board.pieces_for_color(@current_player)

      # No pieces left
      if current_pieces.empty?
        @status = :completed
        @winner = @current_player == :red ? :black : :red
        return
      end

      # No valid moves available
      has_moves = current_pieces.any? do |piece|
        square = @board.square_at(piece.row, piece.col)
        piece.valid_moves(@board).any?
      end

      unless has_moves
        @status = :completed
        @winner = @current_player == :red ? :black : :red
      end
    end
  end
end

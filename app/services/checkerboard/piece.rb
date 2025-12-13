module Checkerboard
  class Piece
    attr_reader :color
    attr_accessor :row, :col

    def initialize(color, row, col, is_king = false)
      @color = color
      @row = row
      @col = col
      @is_king = is_king
    end

    def king?
      @is_king
    end

    def make_king!
      @is_king = true
    end

    # Calculate all valid destination squares for this piece
    def valid_moves(board)
      moves = []

      # Regular moves (one square diagonal)
      move_directions.each do |dir_row, dir_col|
        new_row = @row + dir_row
        new_col = @col + dir_col
        target = board.square_at(new_row, new_col)

        moves << target if target && target.empty?
      end

      # Capture moves (jump over opponent)
      capture_directions.each do |dir_row, dir_col|
        jumped_row = @row + dir_row
        jumped_col = @col + dir_col
        landing_row = @row + (dir_row * 2)
        landing_col = @col + (dir_col * 2)

        jumped_square = board.square_at(jumped_row, jumped_col)
        landing_square = board.square_at(landing_row, landing_col)

        next unless jumped_square && landing_square
        next unless jumped_square.occupied? && landing_square.empty?
        next unless jumped_square.piece.color != @color

        moves << landing_square
      end

      moves
    end

    def to_hash
      {
        color: @color,
        row: @row,
        col: @col,
        is_king: @is_king
      }
    end

    def self.from_hash(data)
      new(data[:color].to_sym, data[:row], data[:col], data[:is_king])
    end

    private

    def move_directions
      if king?
        # Kings can move in all diagonal directions
        [[-1, -1], [-1, 1], [1, -1], [1, 1]]
      elsif @color == :red
        # Red moves down the board (increasing row)
        [[1, -1], [1, 1]]
      else
        # Black moves up the board (decreasing row)
        [[-1, -1], [-1, 1]]
      end
    end

    def capture_directions
      move_directions # Same as move directions for capture checks
    end
  end
end

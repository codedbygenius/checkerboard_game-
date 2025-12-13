module Checkerboard
  class Move
    attr_reader :from_square, :to_square, :board

    def initialize(from_square, to_square, board = nil)
      @from_square = from_square
      @to_square = to_square
      @board = board
    end

    def valid_for_piece?(piece, board)
      piece.valid_moves(board).include?(@to_square)
    end

    def is_capture?
      row_diff = (@to_square.row - @from_square.row).abs
      col_diff = (@to_square.col - @from_square.col).abs

      row_diff == 2 && col_diff == 2
    end

    def captured_square
      return nil unless is_capture? && @board

      captured_row = (@from_square.row + @to_square.row) / 2
      captured_col = (@from_square.col + @to_square.col) / 2

      @board.square_at(captured_row, captured_col)
    end
  end
end

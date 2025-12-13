module Checkerboard
  class Square
    attr_reader :row, :col
    attr_accessor :piece

    def initialize(row, col)
      @row = row
      @col = col
      @piece = nil
    end

    # Only dark squares are playable in checkers
    def playable?
      (@row + @col).odd?
    end

    def occupied?
      !@piece.nil?
    end

    def empty?
      @piece.nil?
    end

    def to_s
      "(#{@row}, #{@col})"
    end
  end
end

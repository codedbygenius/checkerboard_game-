require 'test_helper'

class CheckerboardGameTest < ActiveSupport::TestCase
  test "initializes with red player going first" do
    game = Checkerboard::CheckerboardGame.new
    assert_equal :red, game.current_player
    assert_equal :active, game.status
  end

  test "initializes board with 12 pieces per side" do
    game = Checkerboard::CheckerboardGame.new
    red_pieces = game.board.pieces_for_color(:red)
    black_pieces = game.board.pieces_for_color(:black)

    assert_equal 12, red_pieces.count
    assert_equal 12, black_pieces.count
  end

  test "allows valid forward move for red" do
    game = Checkerboard::CheckerboardGame.new
    result = game.make_move(2, 1, 3, 0)

    assert result[:success]
    assert_equal :black, game.current_player
  end

  test "prevents moving opponent's piece" do
    game = Checkerboard::CheckerboardGame.new
    result = game.make_move(5, 0, 4, 1) # Try to move black piece

    assert_not result[:success]
    assert_equal "Not your piece", result[:error]
  end

  test "promotes piece to king when reaching opposite end" do
    game = Checkerboard::CheckerboardGame.new
    # Setup a scenario where red can reach row 7
    # This would require manipulating the board state
    # For now, this is a placeholder for more comprehensive tests
  end
end

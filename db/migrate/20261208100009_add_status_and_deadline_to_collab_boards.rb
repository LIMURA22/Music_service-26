class AddStatusAndDeadlineToCollabBoards < ActiveRecord::Migration[8.1]
  def change
    add_column :collab_boards, :status, :string, null: false, default: "open"
    add_column :collab_boards, :deadline, :date
    add_index :collab_boards, :status
  end
end

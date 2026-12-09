require "test_helper"

class CategoryTest < ActiveSupport::TestCase
  test "generates transliterated slug from russian name" do
    category = Category.create!(name: "Сведение и мастеринг")
    assert_equal "svedenie-i-mastering", category.slug
  end

  test "slug must be unique" do
    category = Category.new(name: "Гитара 2", slug: "gitara")
    assert_not category.valid?
    assert category.errors.key?(:slug)
  end

  test "rejects slug with invalid characters" do
    category = Category.new(name: "Тест", slug: "Не slug!")
    assert_not category.valid?
  end

  test "find_by_slug_or_id! finds by slug and by id" do
    guitar = categories(:guitar)
    assert_equal guitar, Category.find_by_slug_or_id!("gitara")
    assert_equal guitar, Category.find_by_slug_or_id!(guitar.id.to_s)
    assert_raises(ActiveRecord::RecordNotFound) { Category.find_by_slug_or_id!("nope") }
  end

  test "self_and_descendant_ids includes nested subcategories" do
    electric = Category.create!(name: "Электрогитара", parent: categories(:guitar))
    ids = categories(:instruments).self_and_descendant_ids
    assert_equal [ categories(:instruments).id, categories(:guitar).id, electric.id ].sort, ids.sort
  end

  test "roots and children" do
    assert_includes Category.roots, categories(:instruments)
    assert_not_includes Category.roots, categories(:guitar)
    assert_includes categories(:instruments).children, categories(:guitar)
  end
end

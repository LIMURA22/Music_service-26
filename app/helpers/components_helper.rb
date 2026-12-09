module ComponentsHelper
  LEVELS = %i[atoms molecules organisms].freeze

  def atom(name, **locals, &block) = component(:atoms, name, **locals, &block)
  def molecule(name, **locals, &block) = component(:molecules, name, **locals, &block)
  def organism(name, **locals, &block) = component(:organisms, name, **locals, &block)

  private

  def component(level, name, **locals, &block)
    raise ArgumentError, "Неизвестный уровень #{level}" unless LEVELS.include?(level)

    path = "components/#{level}/#{name}"
    block ? render(layout: path, locals: locals, &block) : render(partial: path, locals: locals)
  end
end

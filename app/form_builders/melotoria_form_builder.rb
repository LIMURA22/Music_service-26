class MelotoriaFormBuilder < ActionView::Helpers::FormBuilder
  INPUTS = %i[text_field email_field password_field url_field number_field date_field
              telephone_field text_area file_field select collection_select].freeze

  def field(attribute, as: :text_field, label_text: nil, hint: nil, collection: nil, select_options: {}, **options)
    raise ArgumentError, "Неизвестный тип поля #{as}" unless INPUTS.include?(as)

    errors = object.respond_to?(:errors) ? object.errors[attribute] : []
    options[:class] = [ "input", options[:class], ("is-invalid" if errors.any?) ].compact.join(" ")

    @template.content_tag(:div, class: "field") do
      @template.safe_join([
        label(attribute, label_text, class: "field__label"),
        build_input(as, attribute, collection, select_options, options),
        (@template.content_tag(:p, hint, class: "field__hint") if hint),
        (@template.content_tag(:p, errors.to_sentence, class: "field__error") if errors.any?)
      ].compact)
    end
  end

  def check(attribute, label:)
    @template.content_tag(:label, class: "checkbox") do
      @template.safe_join([ check_box(attribute), @template.content_tag(:span, label) ])
    end
  end

  def primary(text, **options)
    submit(text, **options, class: [ "btn btn--primary", options[:class] ].compact.join(" "))
  end

  def error_summary
    return unless object.respond_to?(:errors) && object.errors.any?

    @template.render "components/molecules/form_errors", errors: object.errors
  end

  private

  def build_input(as, attribute, collection, select_options, options)
    case as
    when :select then select(attribute, collection, select_options, options)
    when :collection_select
      collection_select(attribute, collection, :id, :name, select_options, options)
    else public_send(as, attribute, options)
    end
  end
end

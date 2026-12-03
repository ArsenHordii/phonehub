# Транслітерація українських літер (за постановою КМУ № 55 від 27.01.2010,
# спрощено — без особливих правил для початку слова). Використовується
# в String#parameterize для адрес (slug) телефонів:
# "Нокія 3310" -> "nokiia-3310". Власний код.
uk_letters = {
  "а" => "a", "б" => "b", "в" => "v", "г" => "h", "ґ" => "g", "д" => "d",
  "е" => "e", "є" => "ie", "ж" => "zh", "з" => "z", "и" => "y", "і" => "i",
  "ї" => "i", "й" => "i", "к" => "k", "л" => "l", "м" => "m", "н" => "n",
  "о" => "o", "п" => "p", "р" => "r", "с" => "s", "т" => "t", "у" => "u",
  "ф" => "f", "х" => "kh", "ц" => "ts", "ч" => "ch", "ш" => "sh",
  "щ" => "shch", "ь" => "", "ю" => "iu", "я" => "ia", "'" => "", "’" => ""
}.freeze

{
  uk: {
    i18n: {
      transliterate: {
        rule: lambda { |string|
          latin = string.each_char.map { |char| uk_letters.fetch(char.downcase, char) }.join
          ActiveSupport::Inflector.transliterate(latin, locale: :en)
        }
      }
    }
  }
}

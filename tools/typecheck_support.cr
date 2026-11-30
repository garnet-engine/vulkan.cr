# Compiles generated command bodies without invoking native commands.
def self.sample(type : T.class) : T forall T
  {% if T < Record %}
    T.new
  {% elsif T < Resource %}
    {% name = T.name.split("::").last %}
    T.new(VK::{{name.id}}.new(0_u64))
  {% elsif T == String %}
    ""
  {% elsif T < Array %}
    T.new
  {% elsif T < StaticArray %}
    T.new { 0_f32 }
  {% elsif T == Bytes %}
    Bytes.empty
  {% else %}
    T.new(0)
  {% end %}
end

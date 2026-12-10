{# Generic NBNL Object Register index.adoc template.
   Input: a JSON-LD document passed to the template as `data`. #}

{% macro render_value(value) -%}
{%- if value is mapping -%}
    {%- if '@id' in value -%}
        {%- set uri = value['@id'] -%}
        {%- if uri.startswith('http://') or uri.startswith('https://') -%}
            {{ uri }}[{{ uri }}]
        {%- else -%}
            {{ uri }}
        {%- endif -%}
    {%- elif '@value' in value -%}
        {{ value['@value'] }}
    {%- else -%}
        {{ value }}
    {%- endif -%}
{%- elif value is sequence and value is not string -%}
    {%- for item in value -%}
        {%- if not loop.first %}; {% endif -%}
        {{ render_value(item) }}
    {%- endfor -%}
{%- else -%}
    {{ value }}
{%- endif -%}
{%- endmacro %}

= {{ data.get('dcterms:title', 'Object Register') }}

Maintainer::
    mailto:teamsemantiek@netbeheernederland.nl[Team Semantiek] (Netbeheer Nederland)
{% if data.get('dcterms:hasVersion') %}
Version::
    {{ render_value(data['dcterms:hasVersion']) }}
{% endif %}
{% if data.get('dcterms:issued') %}
Release date::
    {{ data['dcterms:issued'].get('@value', data['dcterms:issued'])[:10] }}
{% endif %}

The _{{ data.get('dcterms:title', 'Object Register') }}_ is a predefined, controlled set of permissible
values used to ensure consistency and interoperability in data exchange,
validation, and interpretation. Each value in the list provides a clear
definition and may be associated with metadata such as descriptions, status, or
authoritative source.

This list is maintained by _Team Semantiek_ and is considered authoritative
within the scope of the object register.

== JSON-LD Source

* xref:schema:attachment$examples/jsonld/object-register.latest.jsonld[NBNL Object Register JSON-LD source latest]

{% set excluded_types = [
    'cim:Voltage'
] %}

{% for type_name, objects in data.get('@graph', [])|groupby('@type') %}
{% if type_name not in excluded_types %}
== {{ type_name }}

[cols="3,3,4,3",width=100%]
|===
|mRID |Name |Description |Definition

{% for obj in objects %}
|{{ obj.get('cim:IdentifiedObject.mRID', '') }}
|{{ obj.get('cim:IdentifiedObject.name', '') }}
|{{ obj.get('cim:IdentifiedObject.description', '') }}
|{% set match = obj.get('skos:exactMatch') %}{% if match is mapping and match.get('@id') %}{{ match['@id'] }}[Definition]{% elif match is sequence and match is not string %}{% for item in match %}{% if not loop.first %}; {% endif %}{% if item is mapping and item.get('@id') %}{{ item['@id'] }}[Definition]{% else %}{{ render_value(item) }}{% endif %}{% endfor %}{% endif %}

{% endfor %}
|===
{% endif %}
{% endfor %}

{{- define "trakr.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "trakr.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "trakr.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "trakr.labels" -}}
helm.sh/chart: {{ include "trakr.chart" . }}
{{ include "trakr.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "trakr.selectorLabels" -}}
app.kubernetes.io/name: {{ include "trakr.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "trakr.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "trakr.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{- define "trakr.postgresql.fullname" -}}
{{- printf "%s-postgresql" (include "trakr.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "trakr.postgresql.secretName" -}}
{{- if .Values.postgresql.auth.existingSecret }}
{{- .Values.postgresql.auth.existingSecret }}
{{- else }}
{{- include "trakr.postgresql.fullname" . }}
{{- end }}
{{- end }}

{{- define "trakr.postgresql.selectorLabels" -}}
app.kubernetes.io/name: {{ include "trakr.postgresql.fullname" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "trakr.postgresql.labels" -}}
helm.sh/chart: {{ include "trakr.chart" . }}
{{ include "trakr.postgresql.selectorLabels" . }}
app.kubernetes.io/component: postgresql
app.kubernetes.io/version: {{ .Values.postgresql.image.tag | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "trakr.pgadmin.fullname" -}}
{{- printf "%s-pgadmin" (include "trakr.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "trakr.pgadmin.secretName" -}}
{{- if .Values.pgadmin.auth.existingSecret }}
{{- .Values.pgadmin.auth.existingSecret }}
{{- else }}
{{- include "trakr.pgadmin.fullname" . }}
{{- end }}
{{- end }}

{{- define "trakr.pgadmin.selectorLabels" -}}
app.kubernetes.io/name: {{ include "trakr.pgadmin.fullname" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "trakr.pgadmin.labels" -}}
helm.sh/chart: {{ include "trakr.chart" . }}
{{ include "trakr.pgadmin.selectorLabels" . }}
app.kubernetes.io/component: pgadmin
app.kubernetes.io/version: {{ .Values.pgadmin.image.tag | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "trakr.api.fullname" -}}
{{- printf "%s-api" (include "trakr.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "trakr.api.secretName" -}}
{{- if .Values.api.auth.existingSecret }}
{{- .Values.api.auth.existingSecret }}
{{- else }}
{{- include "trakr.api.fullname" . }}
{{- end }}
{{- end }}

{{- define "trakr.api.selectorLabels" -}}
app.kubernetes.io/name: {{ include "trakr.api.fullname" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "trakr.api.labels" -}}
helm.sh/chart: {{ include "trakr.chart" . }}
{{ include "trakr.api.selectorLabels" . }}
app.kubernetes.io/component: api
app.kubernetes.io/version: {{ .Values.api.image.tag | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "trakr.streamProcessing.fullname" -}}
{{- printf "%s-stream-processing" (include "trakr.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "trakr.streamProcessing.selectorLabels" -}}
app.kubernetes.io/name: {{ include "trakr.streamProcessing.fullname" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "trakr.streamProcessing.labels" -}}
helm.sh/chart: {{ include "trakr.chart" . }}
{{ include "trakr.streamProcessing.selectorLabels" . }}
app.kubernetes.io/component: stream-processing
app.kubernetes.io/version: {{ .Values.api.image.tag | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "trakr.api.env" -}}
- name: DB_HOST
  value: {{ include "trakr.postgresql.fullname" . | quote }}
- name: DB_PORT
  value: "5432"
- name: DB_USER
  valueFrom:
    secretKeyRef:
      name: {{ include "trakr.postgresql.secretName" . }}
      key: POSTGRES_USER
- name: DB_PASSWORD
  valueFrom:
    secretKeyRef:
      name: {{ include "trakr.postgresql.secretName" . }}
      key: POSTGRES_PASSWORD
- name: DB_NAME
  valueFrom:
    secretKeyRef:
      name: {{ include "trakr.postgresql.secretName" . }}
      key: POSTGRES_DB
- name: SECRET_KEY
  valueFrom:
    secretKeyRef:
      name: {{ include "trakr.api.secretName" . }}
      key: SECRET_KEY
- name: DEBUG
  value: "false"
- name: LOG_FILE
  value: ""
- name: CORS_ORIGINS
  value: {{ .Values.api.corsOrigins | toJson | quote }}
- name: KAFKA_BOOTSTRAP_SERVERS
  value: {{ required "api.kafka.bootstrapServers is required when components.api is true" .Values.api.kafka.bootstrapServers | quote }}
{{- end }}

{{- define "trakr.simulator.fullname" -}}
{{- printf "%s-simulator" (include "trakr.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "trakr.connect.envConfigMap" -}}
{{- printf "%s-connect-env" .Release.Name }}
{{- end }}

{{- define "trakr.connect.address" -}}
{{- if .Values.connect.adsb.address -}}
{{- .Values.connect.adsb.address -}}
{{- else -}}
{{- printf "%s:%v" (include "trakr.simulator.fullname" .) .Values.simulator.service.port -}}
{{- end -}}
{{- end }}

{{- define "trakr.simulator.selectorLabels" -}}
app.kubernetes.io/name: {{ include "trakr.simulator.fullname" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "trakr.simulator.labels" -}}
helm.sh/chart: {{ include "trakr.chart" . }}
{{ include "trakr.simulator.selectorLabels" . }}
app.kubernetes.io/component: simulator
app.kubernetes.io/version: {{ .Values.simulator.image.tag | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

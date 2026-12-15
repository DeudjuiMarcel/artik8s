
{{- define "tp-revision.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}



{{- define "tp-revision.selectorLabels" -}}
app: {{ .component }}
{{/* app.kubernetes.io/component: {{ .component }}+ */}}
{{- end -}}


{{/* Variables d'environnement communes aux backends.on lit les values now avec .root.Values Reçoit (dict "root" $root) */}}
{{- define "tp-revision.backendEnv" -}}
env:
  - name: DB_HOST
    valueFrom:
      configMapKeyRef:
        name: {{ include "tp-revision.fullname" .root }}-config  # Nom de la ConfigMap
        key: "DB_HOST" 
  - name: DB_PORT
    value: {{ .root.Values.postgres.port | default 5432 | quote }}
  - name: DB_NAME
    value: {{ .root.Values.postgres.database | quote }}
  - name: DB_USER
    value: {{ .root.Values.postgres.username | quote }}
  - name: DB_PASSWORD
    valueFrom:
      secretKeyRef:
        name: {{ include "tp-revision.fullname" .root }}-postgres
        key: {{ .root.Values.postgres.secretKey | default "POSTGRES_PASSWORD" }}
{{- end -}}



{{/* Nom complet préfixé par la release : évite les collisions entre installations */}}
{{- define "tp-revision.fullname" -}}
{{- if contains .Release.Name (include "tp-revision.name" .) -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name (include "tp-revision.name" .) | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{/* Labels communs, standards Kubernetes */}}
{{- define "tp-revision.labels" -}}
app.kubernetes.io/name: {{ include "tp-revision.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
{{- end -}}

{{/* Référence d'image : registry/composant:tag */}}
{{- define "tp-revision.image" -}}
{{- printf "%s/%s%s:%s" .root.Values.image.registry .root.Values.image.prefix .component
      (default .root.Chart.AppVersion .root.Values.image.tag) -}}
{{- end -}}

{{/* Nom du Secret : celui fourni, sinon celui du chart */}}
{{- define "tp-revision.postgresSecret" -}}
{{- if .Values.postgres.existingSecret -}}
{{- .Values.postgres.existingSecret -}}
{{- else -}}
{{- printf "%s-postgres" (include "tp-revision.fullname" .) -}}
{{- end -}}
{{- end -}}
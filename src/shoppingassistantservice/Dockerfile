# Copyright 2024 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

FROM python:3.15.3-slim@sha256:b70a7fb3e60ceaf202ec9643be7d05cfddd334840ec58c54cda64242d743e41d AS base

FROM base AS builder

RUN apt-get -qq update \
    && apt-get install -y --no-install-recommends g++ \
    && rm -rf /var/lib/apt/lists/*

# 获取依赖包
COPY requirements.txt .
RUN pip install -r requirements.txt

FROM base
# 启用无缓冲日志输出
ENV PYTHONUNBUFFERED=1

# 获取依赖包
WORKDIR /shoppingassistantservice

# 从构建阶段复制依赖包
COPY --from=builder /usr/local/lib/python3.15/ /usr/local/lib/python3.15/

# 添加应用代码
COPY . .

# 设置监听端口
ENV PORT="8080"
EXPOSE 8080

ENTRYPOINT ["python", "shoppingassistantservice.py"]

import { NestFactory } from '@nestjs/core';
import { ValidationPipe } from '@nestjs/common';
import type { CorsOptions } from '@nestjs/common/interfaces/external/cors-options.interface';
import { AppModule } from './app.module.js';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  const configuredOrigins = (process.env.CORS_ORIGINS ?? '')
    .split(',')
    .map((origin) => origin.trim())
    .filter(Boolean);
  const isProduction = process.env.NODE_ENV === 'production';

  const corsOptions: CorsOptions = {
    origin: (origin, callback) => {
      const isLocalDevelopmentOrigin =
        !isProduction &&
        !!origin &&
        /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin);
      const isConfiguredOrigin = !!origin && configuredOrigins.includes(origin);

      // Requests without an Origin header are commonly sent by native apps
      // and command-line clients, which do not rely on browser CORS.
      if (!origin || isConfiguredOrigin || isLocalDevelopmentOrigin) {
        callback(null, true);
      } else {
        callback(new Error('Origin tidak diizinkan oleh CORS'), false);
      }
    },
    methods: ['GET', 'POST', 'PATCH', 'PUT', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
  };

  app.enableCors(corsOptions);
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      transform: true,
      forbidNonWhitelisted: true,
    }),
  );

  await app.listen(process.env.PORT ?? 3000);
}

void bootstrap();

import { Controller, Post, UseInterceptors, UploadedFile, BadRequestException } from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { diskStorage } from 'multer';
import { v4 as uuidv4 } from 'uuid';
import { extname } from 'path';

export const storage = {
    storage: diskStorage({
        destination: './uploads',
        filename: (req, file, cb) => {
            const filename: string = uuidv4();
            const extension: string = extname(file.originalname);
            cb(null, `${filename}${extension}`);
        },
    }),
    fileFilter: (req: any, file: any, cb: any) => {
        if (file.mimetype.match(/\/(jpg|jpeg|png|gif|webp)$/)) {
            cb(null, true);
        } else {
            cb(new BadRequestException('Разрешены только файлы картинок (JPG, PNG, WEBP)'), false);
        }
    },
    limits: {
        fileSize: 5 * 1024 * 1024, // 5MB Limit
    },
};

@Controller('upload')
export class UploadController {

    @Post()
    @UseInterceptors(FileInterceptor('file', storage))
    uploadFile(@UploadedFile() file: Express.Multer.File) {
        if (!file) {
            throw new BadRequestException('Файл не найден');
        }

        // Return relative url path 
        const fileUrl = `/uploads/${file.filename}`;
        return {
            success: 1,
            file: {
                url: fileUrl,
            }
        };
    }
}
